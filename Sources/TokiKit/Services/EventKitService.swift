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
        var results: [CalendarSourceInfo] = []

        if calendarAccessState == .authorized {
            let cals = store.calendars(for: .event)
            for cal in cals {
                results.append(
                    CalendarSourceInfo(
                        id: cal.calendarIdentifier,
                        title: cal.title,
                        accountName: cal.source?.title ?? localLabel,
                        color: Self.extractRGB(from: cal.cgColor),
                        isReminderList: false,
                        isEditable: cal.allowsContentModifications
                    )
                )
            }
        }

        if includeReminders && reminderAccessState == .authorized {
            let rCals = store.calendars(for: .reminder)
            for cal in rCals {
                results.append(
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
        return store.defaultCalendarForNewEvents?.calendarIdentifier
    }

    public func defaultReminderCalendarID() -> String? {
        guard reminderAccessState == .authorized else { return nil }
        return store.defaultCalendarForNewReminders()?.calendarIdentifier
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
            let visibleCals = store.calendars(for: .event).filter { !hiddenCalendarIDs.contains($0.calendarIdentifier) }
            if !visibleCals.isEmpty {
                let predicate = store.predicateForEvents(withStart: startDate, end: endDate, calendars: visibleCals)
                let events = store.events(matching: predicate)
                for ev in events {
                    allItems.append(Self.mapEvent(ev, strings: s))
                }
            }
        }

        // 2. Fetch EKReminders within [startDate, endDate]
        if includeReminders && reminderAccessState == .authorized {
            let visibleReminderCals = store.calendars(for: .reminder).filter {
                !hiddenCalendarIDs.contains($0.calendarIdentifier)
            }
            if !visibleReminderCals.isEmpty {
                let reminders = await fetchRemindersAsync(in: visibleReminderCals, start: startDate, end: endDate, strings: s)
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
        in calendars: [EKCalendar],
        start: Date,
        end: Date,
        strings: L10nStrings
    ) async -> [AgendaItem] {
        let incompletePredicate = store.predicateForIncompleteReminders(
            withDueDateStarting: nil,
            ending: end,
            calendars: calendars
        )
        let completedPredicate = store.predicateForCompletedReminders(
            withCompletionDateStarting: start,
            ending: end,
            calendars: calendars
        )

        let incomplete = await runReminderFetch(incompletePredicate)
        let completed = await runReminderFetch(completedPredicate)

        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: Date())

        var mapped: [AgendaItem] = []
        for item in incomplete + completed {
            guard let mappedItem = Self.mapReminder(item, windowStart: start, windowEnd: end, todayStart: todayStart, strings: strings) else {
                continue
            }
            mapped.append(mappedItem)
        }
        return mapped
    }

    private func runReminderFetch(_ predicate: NSPredicate) async -> [EKReminder] {
        final class Box: @unchecked Sendable {
            let items: [EKReminder]
            init(_ items: [EKReminder]) { self.items = items }
        }
        let boxed = await withCheckedContinuation { (continuation: CheckedContinuation<Box, Never>) in
            store.fetchReminders(matching: predicate) { reminders in
                continuation.resume(returning: Box(reminders ?? []))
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

        try store.save(event, span: .thisEvent, commit: true)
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

    // MARK: - Pure Mappers

    private static func mapEvent(_ ev: EKEvent, strings: L10nStrings) -> AgendaItem {
        let entityID = ev.eventIdentifier ?? ev.calendarItemIdentifier
        let startTS = Int(ev.startDate.timeIntervalSince1970)
        let uniqueID = "\(entityID)#\(startTS)"
        let color = extractRGB(from: ev.calendar?.cgColor)
        let meeting = MeetingLinkDetector.detect(url: ev.url, location: ev.location, notes: ev.notes)
        let firstRelativeAlarmMinutes: Int? = ev.alarms?.first.map { alarm in
            max(Int(round(-alarm.relativeOffset / 60.0)), 0)
        }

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
            location: ev.location,
            notes: ev.notes,
            url: ev.url,
            meeting: meeting,
            alertMinutesBefore: firstRelativeAlarmMinutes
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
