import AppKit
import EventKit
import Foundation

public enum EventAccessState: Sendable, Equatable {
    case notDetermined
    case authorized
    case denied

    public static func from(_ status: EKAuthorizationStatus) -> EventAccessState {
        switch status {
        case .fullAccess:
            return .authorized
        case .notDetermined:
            return .notDetermined
        case .writeOnly, .denied, .restricted:
            return .denied
        @unknown default:
            return .denied
        }
    }
}

public enum EventKitServiceError: LocalizedError, Sendable, Equatable {
    case calendarPermissionDenied
    case reminderPermissionDenied
    case noWritableCalendarFound
    case itemNotFound
    case emptyTitle

    public var isTCCPermissionError: Bool {
        self == .calendarPermissionDenied || self == .reminderPermissionDenied
    }

    public var isRemindersPermissionError: Bool {
        self == .reminderPermissionDenied
    }

    public func message(in language: ResolvedLanguage) -> String {
        let s = L10n.strings(for: language)
        switch self {
        case .calendarPermissionDenied: return s.errCalendarDenied
        case .reminderPermissionDenied: return s.errReminderDenied
        case .noWritableCalendarFound: return s.errNoWritableCalendar
        case .itemNotFound: return s.errItemNotFound
        case .emptyTitle: return s.errEmptyTitle
        }
    }

    public var errorDescription: String? {
        let lang = AppLanguage(rawValue: UserDefaults.standard.string(forKey: "appLanguage") ?? "")?.resolved
            ?? ResolvedLanguage.fromSystem()
        return message(in: lang)
    }
}

public final class EventKitService: @unchecked Sendable {
    private let store = EKEventStore()
    private let lock = NSLock()

    public init() {}

    private func withStoreLock<T>(_ body: () throws -> T) rethrows -> T {
        lock.lock()
        defer { lock.unlock() }
        return try body()
    }

    public var calendarAccessState: EventAccessState {
        EventAccessState.from(EKEventStore.authorizationStatus(for: .event))
    }

    public var reminderAccessState: EventAccessState {
        EventAccessState.from(EKEventStore.authorizationStatus(for: .reminder))
    }

    public func requestCalendarAccess() async -> Bool {
        do {
            return try await store.requestFullAccessToEvents()
        } catch {
            return false
        }
    }

    public func requestReminderAccess() async -> Bool {
        do {
            return try await store.requestFullAccessToReminders()
        } catch {
            return false
        }
    }

    public func availableCalendars(includeReminders: Bool, language: ResolvedLanguage = .zhHans) -> [CalendarSourceInfo] {
        let s = L10n.strings(for: language)
        let localLabel = L10n.localAccountName(in: language)
        let calAuth = calendarAccessState == .authorized
        let remAuth = includeReminders && (reminderAccessState == .authorized)

        let results: [CalendarSourceInfo] = withStoreLock {
            var list: [CalendarSourceInfo] = []
            if calAuth {
                let cals = store.calendars(for: .event)
                for cal in cals {
                    list.append(
                        CalendarSourceInfo(
                            id: cal.calendarIdentifier,
                            title: cal.title,
                            accountName: cal.source?.title ?? localLabel,
                            color: Self.extractRGB(from: cal.cgColor),
                            isReminderList: false,
                            isEditable: cal.allowsContentModifications,
                            isHolidayCalendar: Self.detectHolidayCalendar(cal)
                        )
                    )
                }
            }

            if remAuth {
                let rCals = store.calendars(for: .reminder)
                for cal in rCals {
                    list.append(
                        CalendarSourceInfo(
                            id: cal.calendarIdentifier,
                            title: cal.title,
                            accountName: "\(cal.source?.title ?? s.reminderSegment) · \(s.reminderSegment)",
                            color: Self.extractRGB(from: cal.cgColor),
                            isReminderList: true,
                            isEditable: cal.allowsContentModifications
                        )
                    )
                }
            }
            return list
        }

        return results.sorted {
            if $0.isReminderList != $1.isReminderList {
                return !$0.isReminderList
            }
            if $0.accountName != $1.accountName {
                return $0.accountName < $1.accountName
            }
            return $0.title < $1.title
        }
    }

    public func defaultEventCalendarID() -> String? {
        guard calendarAccessState == .authorized else { return nil }
        return withStoreLock {
            store.defaultCalendarForNewEvents?.calendarIdentifier
        }
    }

    public func defaultReminderCalendarID() -> String? {
        guard reminderAccessState == .authorized else { return nil }
        return withStoreLock {
            store.defaultCalendarForNewReminders()?.calendarIdentifier
        }
    }

    public func fetchEventsSync(
        from startDate: Date,
        to endDate: Date,
        hiddenCalendarIDs: Set<String> = [],
        language: ResolvedLanguage = .zhHans
    ) -> [AgendaItem] {
        guard calendarAccessState == .authorized else { return [] }
        let s = L10n.strings(for: language)
        let mapped: [AgendaItem] = withStoreLock {
            let cals = store.calendars(for: .event).filter { !hiddenCalendarIDs.contains($0.calendarIdentifier) }
            guard !cals.isEmpty else { return [] }
            let predicate = store.predicateForEvents(withStart: startDate, end: endDate, calendars: cals)
            return store.events(matching: predicate).map { Self.mapEvent($0, strings: s) }
        }
        return mapped.sorted {
            if $0.isAllDay != $1.isAllDay { return $0.isAllDay && !$1.isAllDay }
            return $0.startDate < $1.startDate
        }
    }

    public func fetchAgendaItems(
        from startDate: Date,
        to endDate: Date,
        hiddenCalendarIDs: Set<String>,
        includeReminders: Bool,
        language: ResolvedLanguage = .zhHans
    ) async -> [AgendaItem] {
        await Task.detached(priority: .userInitiated) { [self] in
            await self.fetchAgendaItemsOffMain(
                from: startDate,
                to: endDate,
                hiddenCalendarIDs: hiddenCalendarIDs,
                includeReminders: includeReminders,
                language: language
            )
        }.value
    }

    private func fetchAgendaItemsOffMain(
        from startDate: Date,
        to endDate: Date,
        hiddenCalendarIDs: Set<String>,
        includeReminders: Bool,
        language: ResolvedLanguage
    ) async -> [AgendaItem] {
        let s = L10n.strings(for: language)
        var allItems: [AgendaItem] = []

        // 1. Fetch EKEvents within [startDate, endDate]
        if calendarAccessState == .authorized {
            let mappedEvents: [AgendaItem] = withStoreLock {
                let visibleCals = store.calendars(for: .event).filter { !hiddenCalendarIDs.contains($0.calendarIdentifier) }
                guard !visibleCals.isEmpty else { return [] }
                let predicate = store.predicateForEvents(withStart: startDate, end: endDate, calendars: visibleCals)
                return store.events(matching: predicate).map { Self.mapEvent($0, strings: s) }
            }
            allItems.append(contentsOf: mappedEvents)
        }

        // 2. Fetch EKReminders within [startDate, endDate]
        if includeReminders && reminderAccessState == .authorized {
            let predicates: (NSPredicate, NSPredicate)? = withStoreLock {
                let visibleReminderCals = store.calendars(for: .reminder).filter {
                    !hiddenCalendarIDs.contains($0.calendarIdentifier)
                }
                guard !visibleReminderCals.isEmpty else { return nil }
                let incompletePredicate = store.predicateForIncompleteReminders(
                    withDueDateStarting: nil,
                    ending: endDate,
                    calendars: visibleReminderCals
                )
                let completedPredicate = store.predicateForCompletedReminders(
                    withCompletionDateStarting: startDate,
                    ending: endDate,
                    calendars: visibleReminderCals
                )
                return (incompletePredicate, completedPredicate)
            }
            if let (incompletePredicate, completedPredicate) = predicates {
                let reminders = await fetchRemindersAsync(
                    incompletePredicate: incompletePredicate,
                    completedPredicate: completedPredicate,
                    start: startDate,
                    end: endDate,
                    strings: s
                )
                allItems.append(contentsOf: reminders)
            }
        }

        return allItems.sorted { lhs, rhs in
            if lhs.isAllDay != rhs.isAllDay {
                return lhs.isAllDay && !rhs.isAllDay
            }
            if lhs.startDate != rhs.startDate {
                return lhs.startDate < rhs.startDate
            }
            return lhs.title < rhs.title
        }
    }

    private func fetchRemindersAsync(
        incompletePredicate: NSPredicate,
        completedPredicate: NSPredicate,
        start: Date,
        end: Date,
        strings: L10nStrings
    ) async -> [AgendaItem] {
        let incomplete = await runReminderFetch(incompletePredicate)
        let completed = await runReminderFetch(completedPredicate)

        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: Date())

        return withStoreLock {
            var mapped: [AgendaItem] = []
            for item in incomplete + completed {
                guard let mappedItem = Self.mapReminder(item, windowStart: start, windowEnd: end, todayStart: todayStart, strings: strings) else {
                    continue
                }
                mapped.append(mappedItem)
            }
            return mapped
        }
    }

    private func runReminderFetch(_ predicate: NSPredicate) async -> [EKReminder] {
        final class Box: @unchecked Sendable {
            let items: [EKReminder]
            init(_ items: [EKReminder]) { self.items = items }
        }
        let boxed = await withCheckedContinuation { (continuation: CheckedContinuation<Box, Never>) in
            _ = withStoreLock {
                store.fetchReminders(matching: predicate) { reminders in
                    continuation.resume(returning: Box(reminders ?? []))
                }
            }
        }
        return boxed.items
    }

    // MARK: - Mutations (Create / Edit / Complete / Quick Alert / Delete)

    public func saveDraft(_ draft: EventDraft) throws {
        let cleanTitle = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else {
            throw EventKitServiceError.emptyTitle
        }

        lock.lock()
        defer { lock.unlock() }

        if draft.isReminder {
            guard reminderAccessState == .authorized else {
                throw EventKitServiceError.reminderPermissionDenied
            }
            let reminder: EKReminder
            if let existingID = draft.editingEntityID,
               let found = store.calendarItem(withIdentifier: existingID) as? EKReminder {
                reminder = found
            } else {
                reminder = EKReminder(eventStore: store)
            }

            let targetCal = draft.calendarID.flatMap { id in
                store.calendars(for: .reminder).first { $0.calendarIdentifier == id && $0.allowsContentModifications }
            } ?? store.defaultCalendarForNewReminders()
              ?? store.calendars(for: .reminder).first(where: \.allowsContentModifications)

            guard let targetCal else {
                throw EventKitServiceError.noWritableCalendarFound
            }

            reminder.calendar = targetCal
            reminder.title = cleanTitle
            reminder.location = draft.location.isEmpty ? nil : draft.location
            reminder.notes = draft.notes.isEmpty ? nil : draft.notes
            reminder.url = URL(string: draft.urlString.trimmingCharacters(in: .whitespacesAndNewlines))

            let cal = Calendar.current
            if draft.isAllDay {
                reminder.dueDateComponents = cal.dateComponents([.year, .month, .day], from: draft.startDate)
            } else {
                reminder.dueDateComponents = cal.dateComponents([.year, .month, .day, .hour, .minute], from: draft.startDate)
            }

            reminder.alarms = draft.alertMinutesBefore.map { [EKAlarm(relativeOffset: TimeInterval(-$0 * 60))] }
            let (existingRemOption, existingRemEnd) = Self.parseRecurrenceOption(from: reminder.recurrenceRules)
            let remRecurrenceChanged = (draft.recurrenceOption != .customPreserved)
                && (draft.recurrenceOption != existingRemOption || !Self.isSameRecurrenceEnd(existingRemEnd, draft.recurrenceEndDate))
            if (draft.editingEntityID == nil || remRecurrenceChanged) && draft.recurrenceOption != .customPreserved {
                reminder.recurrenceRules = Self.makeEKRecurrenceRule(
                    option: draft.recurrenceOption,
                    endDate: draft.recurrenceEndDate
                ).map { [$0] }
            }
            try store.save(reminder, commit: true)
            return
        }

        // EKEvent Create / Update
        guard calendarAccessState == .authorized else {
            throw EventKitServiceError.calendarPermissionDenied
        }

        let event: EKEvent
        if let existingID = draft.editingEntityID,
           let found = locateEvent(identifier: existingID, occurrenceStart: draft.originalStartDate) {
            event = found
        } else {
            event = EKEvent(eventStore: store)
        }

        let targetCal = draft.calendarID.flatMap { id in
            store.calendars(for: .event).first { $0.calendarIdentifier == id && $0.allowsContentModifications }
        } ?? (event.calendar?.allowsContentModifications == true ? event.calendar : nil)
          ?? store.defaultCalendarForNewEvents
          ?? store.calendars(for: .event).first(where: \.allowsContentModifications)

        guard let targetCal else {
            throw EventKitServiceError.noWritableCalendarFound
        }

        event.calendar = targetCal
        event.title = cleanTitle
        event.location = draft.location.isEmpty ? nil : draft.location
        event.isAllDay = draft.isAllDay
        event.startDate = draft.startDate
        event.endDate = draft.endDate >= draft.startDate ? draft.endDate : draft.startDate.addingTimeInterval(3600)
        event.url = URL(string: draft.urlString.trimmingCharacters(in: .whitespacesAndNewlines))
        event.notes = draft.notes.isEmpty ? nil : draft.notes
        event.alarms = draft.alertMinutesBefore.map { [EKAlarm(relativeOffset: TimeInterval(-$0 * 60))] }

        let (existingOption, existingEnd) = Self.parseRecurrenceOption(from: event.recurrenceRules)
        let hadExistingRules = event.hasRecurrenceRules
        let recurrenceChanged = (draft.recurrenceOption != .customPreserved)
            && (draft.recurrenceOption != existingOption || !Self.isSameRecurrenceEnd(existingEnd, draft.recurrenceEndDate))
        if (draft.editingEntityID == nil || recurrenceChanged) && draft.recurrenceOption != .customPreserved {
            event.recurrenceRules = Self.makeEKRecurrenceRule(
                option: draft.recurrenceOption,
                endDate: draft.recurrenceEndDate
            ).map { [$0] }
        }

        let saveSpan: EKSpan = (draft.editingEntityID != nil && recurrenceChanged && (draft.isRecurring || hadExistingRules || event.hasRecurrenceRules))
            ? .futureEvents
            : .thisEvent
        try store.save(event, span: saveSpan, commit: true)
    }

    public func toggleReminderCompletion(_ item: AgendaItem) throws {
        guard reminderAccessState == .authorized else {
            throw EventKitServiceError.reminderPermissionDenied
        }
        lock.lock()
        defer { lock.unlock() }

        guard let reminder = store.calendarItem(withIdentifier: item.entityIdentifier) as? EKReminder else {
            throw EventKitServiceError.itemNotFound
        }
        reminder.isCompleted.toggle()
        reminder.completionDate = reminder.isCompleted ? Date() : nil
        try store.save(reminder, commit: true)
    }

    public func updateQuickAlert(for item: AgendaItem, minutesBefore: Int?) throws {
        lock.lock()
        defer { lock.unlock() }

        if item.isReminder {
            guard let reminder = store.calendarItem(withIdentifier: item.entityIdentifier) as? EKReminder else {
                throw EventKitServiceError.itemNotFound
            }
            reminder.alarms = minutesBefore.map { [EKAlarm(relativeOffset: TimeInterval(-$0 * 60))] }
            try store.save(reminder, commit: true)
        } else {
            guard let event = locateEvent(identifier: item.entityIdentifier, occurrenceStart: item.startDate) else {
                throw EventKitServiceError.itemNotFound
            }
            event.alarms = minutesBefore.map { [EKAlarm(relativeOffset: TimeInterval(-$0 * 60))] }
            try store.save(event, span: .thisEvent, commit: true)
        }
    }

    public func deleteItem(_ item: AgendaItem, scope: RecurrenceDeleteScope = .singleOccurrence) throws {
        lock.lock()
        defer { lock.unlock() }

        if item.isReminder {
            guard reminderAccessState == .authorized else {
                throw EventKitServiceError.reminderPermissionDenied
            }
            guard let reminder = store.calendarItem(withIdentifier: item.entityIdentifier) as? EKReminder else {
                throw EventKitServiceError.itemNotFound
            }
            try store.remove(reminder, commit: true)
        } else {
            guard calendarAccessState == .authorized else {
                throw EventKitServiceError.calendarPermissionDenied
            }
            guard let event = locateEvent(identifier: item.entityIdentifier, occurrenceStart: item.startDate) else {
                throw EventKitServiceError.itemNotFound
            }
            let span: EKSpan = (scope == .futureOccurrences) ? .futureEvents : .thisEvent
            try store.remove(event, span: span, commit: true)
        }
    }

    private func locateEvent(identifier: String, occurrenceStart: Date?) -> EKEvent? {
        if let occurrenceStart {
            let windowStart = occurrenceStart.addingTimeInterval(-86_400)
            let windowEnd = occurrenceStart.addingTimeInterval(86_400 * 2)
            let predicate = store.predicateForEvents(withStart: windowStart, end: windowEnd, calendars: nil)
            let matches = store.events(matching: predicate).filter {
                $0.calendarItemIdentifier == identifier || $0.eventIdentifier == identifier
            }
            if let exact = matches.first(where: { abs($0.startDate.timeIntervalSince(occurrenceStart)) < 60 }) {
                return exact
            }
            if let anyMatch = matches.first {
                return anyMatch
            }
        }
        return store.event(withIdentifier: identifier)
            ?? (store.calendarItem(withIdentifier: identifier) as? EKEvent)
    }

    // MARK: - Pure Mappers & Recurrence / Attendee / Holiday Helpers

    public static func makeEKRecurrenceRule(
        option: EventRecurrenceRuleOption,
        endDate: Date? = nil
    ) -> EKRecurrenceRule? {
        let ekEnd: EKRecurrenceEnd? = endDate.map { rawEnd in
            let endOfDay = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: rawEnd) ?? rawEnd
            return EKRecurrenceEnd(end: endOfDay)
        }

        switch option {
        case .none, .customPreserved:
            return nil
        case .daily:
            return EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: ekEnd)
        case .weekdays:
            let workdays: [EKRecurrenceDayOfWeek] = [
                .monday, .tuesday, .wednesday, .thursday, .friday
            ].map { EKRecurrenceDayOfWeek($0) }
            return EKRecurrenceRule(
                recurrenceWith: .weekly,
                interval: 1,
                daysOfTheWeek: workdays,
                daysOfTheMonth: nil,
                monthsOfTheYear: nil,
                weeksOfTheYear: nil,
                daysOfTheYear: nil,
                setPositions: nil,
                end: ekEnd
            )
        case .weekly:
            return EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: ekEnd)
        case .biweekly:
            return EKRecurrenceRule(recurrenceWith: .weekly, interval: 2, end: ekEnd)
        case .monthly:
            return EKRecurrenceRule(recurrenceWith: .monthly, interval: 1, end: ekEnd)
        case .yearly:
            return EKRecurrenceRule(recurrenceWith: .yearly, interval: 1, end: ekEnd)
        }
    }

    public static func isSameRecurrenceEnd(_ lhs: Date?, _ rhs: Date?) -> Bool {
        switch (lhs, rhs) {
        case (nil, nil):
            return true
        case let (l?, r?):
            return Calendar.current.isDate(l, inSameDayAs: r)
        default:
            return false
        }
    }

    public static func parseRecurrenceOption(
        from rules: [EKRecurrenceRule]?
    ) -> (EventRecurrenceRuleOption, Date?) {
        guard let rules, !rules.isEmpty else {
            return (.none, nil)
        }
        let rule = rules[0]
        let endDate = rule.recurrenceEnd?.endDate

        if rules.count > 1 || (rule.recurrenceEnd?.occurrenceCount ?? 0) > 0 {
            return (.customPreserved, endDate)
        }

        let hasCustomPositions = (rule.daysOfTheMonth?.isEmpty == false)
            || (rule.monthsOfTheYear?.isEmpty == false)
            || (rule.weeksOfTheYear?.isEmpty == false)
            || (rule.daysOfTheYear?.isEmpty == false)
            || (rule.setPositions?.isEmpty == false)

        if hasCustomPositions {
            return (.customPreserved, endDate)
        }

        let dow = rule.daysOfTheWeek ?? []
        if dow.contains(where: { $0.weekNumber != 0 }) {
            return (.customPreserved, endDate)
        }

        switch rule.frequency {
        case .daily:
            guard dow.isEmpty else { return (.customPreserved, endDate) }
            return (rule.interval == 1 ? .daily : .customPreserved, endDate)
        case .weekly:
            let days = Set(dow.map(\.dayOfTheWeek))
            let weekdaysSet: Set<EKWeekday> = [.monday, .tuesday, .wednesday, .thursday, .friday]
            if rule.interval == 1 && dow.count == 5 && days == weekdaysSet {
                return (.weekdays, endDate)
            }
            if dow.isEmpty {
                if rule.interval == 1 { return (.weekly, endDate) }
                if rule.interval == 2 { return (.biweekly, endDate) }
            }
            return (.customPreserved, endDate)
        case .monthly:
            guard dow.isEmpty else { return (.customPreserved, endDate) }
            return (rule.interval == 1 ? .monthly : .customPreserved, endDate)
        case .yearly:
            guard dow.isEmpty else { return (.customPreserved, endDate) }
            return (rule.interval == 1 ? .yearly : .customPreserved, endDate)
        @unknown default:
            return (.customPreserved, endDate)
        }
    }

    public static func isHolidayCalendarTitle(_ title: String, sourceTitle: String? = nil, isEditable: Bool = false, isSubscription: Bool = false) -> Bool {
        guard !isEditable || isSubscription else { return false }
        let combined = "\(title) \(sourceTitle ?? "")".lowercased()
        let keywords = [
            "holiday", "holidays", "节假日", "法定节假日", "法定節假日", "假日", "假期", "节日", "節日",
            "祝日", "日本の祝日", "공휴일", "feiertag", "feiertage", "jours fériés", "fériés",
            "festivos", "días festivos", "święta", "feriados", "свята", "праздники"
        ]
        return keywords.contains { combined.contains($0) }
    }

    private static func detectHolidayCalendar(_ cal: EKCalendar) -> Bool {
        isHolidayCalendarTitle(
            cal.title,
            sourceTitle: cal.source?.title,
            isEditable: cal.allowsContentModifications,
            isSubscription: cal.type == .subscription
        )
    }

    private static func extractAttendees(from ev: EKEvent, strings: L10nStrings) -> [EventAttendeeInfo] {
        var list: [EventAttendeeInfo] = []
        var seenKeys: Set<String> = []

        func mapStatus(_ raw: EKParticipantStatus) -> AttendeeResponseStatus {
            switch raw {
            case .accepted, .completed: return .accepted
            case .declined: return .declined
            case .tentative, .inProcess: return .tentative
            case .pending, .unknown, .delegated: return .pending
            @unknown default: return .pending
            }
        }

        func extractEmail(from url: URL) -> String? {
            let str = url.absoluteString
            if str.lowercased().hasPrefix("mailto:") {
                let mail = String(str.dropFirst(7)).trimmingCharacters(in: .whitespacesAndNewlines)
                return mail.isEmpty ? nil : mail
            }
            return nil
        }

        func cleanName(_ participant: EKParticipant, email: String?) -> String {
            if let name = participant.name?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
                return name
            }
            if let email, !email.isEmpty {
                return email
            }
            let fallback = participant.url.absoluteString
            return fallback.isEmpty ? strings.unnamedParticipant : fallback
        }

        let organizerEmail = ev.organizer.flatMap { extractEmail(from: $0.url) }?.lowercased()
        let organizerURLKey = ev.organizer?.url.absoluteString.lowercased()

        if let org = ev.organizer {
            let email = extractEmail(from: org.url)
            let key = (email ?? org.url.absoluteString).lowercased()
            if !key.isEmpty {
                seenKeys.insert(key)
            }
            // Only show organizer when there are actual attendees or organizer isn't sole self-owner without guests
            if (ev.attendees?.isEmpty == false) {
                list.append(
                    EventAttendeeInfo(
                        id: key.isEmpty ? "organizer" : key,
                        name: cleanName(org, email: email),
                        email: email,
                        status: .accepted,
                        isOrganizer: true,
                        isCurrentUser: org.isCurrentUser
                    )
                )
            }
        }

        for att in ev.attendees ?? [] {
            let email = extractEmail(from: att.url)
            let key = (email ?? att.url.absoluteString).lowercased()
            let matchesOrganizer = (!key.isEmpty && (key == organizerEmail || key == organizerURLKey))
            if matchesOrganizer {
                continue
            }
            let dedupKey = key.isEmpty ? UUID().uuidString : key
            guard !seenKeys.contains(dedupKey) else { continue }
            seenKeys.insert(dedupKey)

            list.append(
                EventAttendeeInfo(
                    id: dedupKey,
                    name: cleanName(att, email: email),
                    email: email,
                    status: mapStatus(att.participantStatus),
                    isOrganizer: false,
                    isCurrentUser: att.isCurrentUser
                )
            )
        }

        return list.sorted { lhs, rhs in
            if lhs.isOrganizer != rhs.isOrganizer { return lhs.isOrganizer }
            if lhs.isCurrentUser != rhs.isCurrentUser { return lhs.isCurrentUser }
            if lhs.status.sortRank != rhs.status.sortRank { return lhs.status.sortRank < rhs.status.sortRank }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    private static func mapEvent(_ ev: EKEvent, strings: L10nStrings) -> AgendaItem {
        let entityID = ev.eventIdentifier ?? ev.calendarItemIdentifier
        let startTS = Int(ev.startDate.timeIntervalSince1970)
        let uniqueID = "\(entityID)#\(startTS)"
        let color = extractRGB(from: ev.calendar?.cgColor)
        let meeting = MeetingLinkDetector.detect(url: ev.url, location: ev.location, notes: ev.notes)
        let firstRelativeAlarmMinutes: Int? = ev.alarms?.first.map { alarm in
            max(Int(round(-alarm.relativeOffset / 60.0)), 0)
        }
        let (recOption, recEnd) = parseRecurrenceOption(from: ev.recurrenceRules)
        let isHoliday = ev.isAllDay && (ev.calendar.map(detectHolidayCalendar) ?? false)

        return AgendaItem(
            id: uniqueID,
            entityIdentifier: entityID,
            kind: .event,
            title: (ev.title?.isEmpty == false) ? ev.title! : strings.untitledEvent,
            calendarID: ev.calendar?.calendarIdentifier ?? "",
            calendarTitle: ev.calendar?.title ?? strings.tabCalendar,
            color: color,
            startDate: ev.startDate,
            endDate: ev.endDate,
            isAllDay: ev.isAllDay,
            isRecurring: ev.hasRecurrenceRules,
            recurrenceOption: recOption,
            recurrenceEndDate: recEnd,
            location: ev.location,
            notes: ev.notes,
            url: ev.url,
            meeting: meeting,
            alertMinutesBefore: firstRelativeAlarmMinutes,
            attendees: extractAttendees(from: ev, strings: strings),
            isHolidayEvent: isHoliday
        )
    }

    private static func mapReminder(
        _ rem: EKReminder,
        windowStart: Date,
        windowEnd: Date,
        todayStart: Date,
        strings: L10nStrings
    ) -> AgendaItem? {
        let cal = Calendar.current
        let dueDate: Date
        let isAllDay: Bool

        if let comps = rem.dueDateComponents, let resolved = cal.date(from: comps) {
            dueDate = resolved
            isAllDay = (comps.hour == nil)
        } else if rem.isCompleted, let compDate = rem.completionDate {
            dueDate = compDate
            isAllDay = true
        } else {
            // Undated incomplete reminders are omitted from calendar date grid to avoid clutter
            return nil
        }

        // Map overdue incomplete reminders to today so user sees them in today's agenda
        let effectiveStart = (!rem.isCompleted && dueDate < todayStart) ? todayStart : dueDate
        guard effectiveStart >= windowStart && effectiveStart <= windowEnd else {
            return nil
        }

        let color = extractRGB(from: rem.calendar?.cgColor)
        let firstRelativeAlarmMinutes: Int? = rem.alarms?.first.map { alarm in
            max(Int(round(-alarm.relativeOffset / 60.0)), 0)
        }
        let (recOption, recEnd) = parseRecurrenceOption(from: rem.recurrenceRules)

        return AgendaItem(
            id: "reminder#\(rem.calendarItemIdentifier)",
            entityIdentifier: rem.calendarItemIdentifier,
            kind: .reminder(isCompleted: rem.isCompleted),
            title: (rem.title?.isEmpty == false) ? rem.title! : strings.untitledReminder,
            calendarID: rem.calendar?.calendarIdentifier ?? "",
            calendarTitle: rem.calendar?.title ?? strings.reminderSegment,
            color: color,
            startDate: effectiveStart,
            endDate: effectiveStart.addingTimeInterval(1800),
            isAllDay: isAllDay,
            isRecurring: rem.hasRecurrenceRules,
            recurrenceOption: recOption,
            recurrenceEndDate: recEnd,
            location: rem.location,
            notes: rem.notes,
            url: rem.url,
            meeting: MeetingLinkDetector.detect(url: rem.url, location: rem.location, notes: rem.notes),
            alertMinutesBefore: firstRelativeAlarmMinutes
        )
    }

    private static func extractRGB(from cgColor: CGColor?) -> RGBColor {
        guard let cgColor,
              let nsColor = NSColor(cgColor: cgColor)?.usingColorSpace(.sRGB) else {
            return .defaultBlue
        }
        return RGBColor(
            red: Double(nsColor.redComponent),
            green: Double(nsColor.greenComponent),
            blue: Double(nsColor.blueComponent)
        )
    }
}
