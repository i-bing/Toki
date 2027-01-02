import AppKit
import CoreGraphics
import EventKit
import Foundation
import Observation

public struct AgendaDaySection: Sendable, Equatable, Identifiable {
    public var id: Date { dayInfo.date }
    public let dayInfo: DayAlmanacInfo
    public let items: [AgendaItem]
}

@MainActor
@Observable
public final class AppStore {
    public var settings: AppSettings
    public let almanac: AlmanacEngine
    public let eventService: EventKitService

    public var now: Date = Date() {
        didSet {
            let bucket = Self.minuteBucket(for: now)
            if bucket != currentMinute {
                let dayChanged = !Calendar.current.isDate(bucket, inSameDayAs: currentMinute)
                currentMinute = bucket
                if dayChanged {
                    rebuildTodayAlmanacCache()
                }
            }
        }
    }
    public private(set) var currentMinute: Date = AppStore.minuteBucket(for: Date())
    public var displayedMonth: Date {
        didSet {
            if displayedMonth != oldValue {
                rebuildMonthGridCache()
            }
        }
    }
    public var selectedDate: Date {
        didSet {
            if selectedDate != oldValue {
                rebuildAgendaCache()
            }
        }
    }

    public var isPopoverShown: Bool = false {
        didSet {
            if isPopoverShown != oldValue {
                if isPopoverShown {
                    handlePopoverWillShow()
                }
                restartClockLoop()
            }
        }
    }

    public var isPinned: Bool = false
    public var isQuickEntryVisible: Bool = false {
        didSet {
            if isQuickEntryVisible && isYearMonthJumpVisible {
                isYearMonthJumpVisible = false
            }
        }
    }
    public var isYearMonthJumpVisible: Bool = false {
        didSet {
            if isYearMonthJumpVisible && isQuickEntryVisible {
                isQuickEntryVisible = false
            }
        }
    }
    public var quickEntryText: String = ""

    public var calendarAccess: EventAccessState = .notDetermined
    public var reminderAccess: EventAccessState = .notDetermined
    public var calendarSources: [CalendarSourceInfo] = []
    public var windowItems: [AgendaItem] = [] {
        didSet {
            rebuildExternalHolidaysCache()
            rebuildTodayAlmanacCache()
            rebuildMonthGridCache()
            rebuildEventDotsCache()
            rebuildAgendaCache()
        }
    }

    // Memoized derived UI collections (zero repeated O(N) work during SwiftUI body evaluation)
    public private(set) var todayAlmanac: DayAlmanacInfo
    public private(set) var monthCells: [DayAlmanacInfo] = []
    public private(set) var monthWeeks: [[DayAlmanacInfo]] = []
    public private(set) var eventDotColorsByDay: [Date: [RGBColor]] = [:]
    public private(set) var externalHolidaysByDay: [Date: String] = [:]
    public private(set) var agendaSections: [AgendaDaySection] = []

    public var activeDetailItem: AgendaItem? = nil
    public var activeEditorDraft: EventDraft? = nil
    public var lastSelectedSettingsTabRawValue: String = "general"

    public var activeServiceError: EventKitServiceError? = nil
    public var statusBannerMessage: String? = nil
    public var holidaySyncStatusMessage: String? = nil
    public var isSyncingHolidays: Bool = false
    public var updateCheckStatus: UpdateCheckStatus = .idle

    public var activeErrorDisplayMessage: String? {
        if let activeServiceError {
            return activeServiceError.message(in: settings.resolvedLanguage)
        }
        return statusBannerMessage
    }

    public func clearErrorBanner() {
        activeServiceError = nil
        statusBannerMessage = nil
    }

    private func recordError(_ error: Error) {
        if let ekErr = error as? EventKitServiceError {
            activeServiceError = ekErr
            statusBannerMessage = nil
        } else {
            activeServiceError = nil
            statusBannerMessage = error.localizedDescription
        }
    }

    // Callbacks hooked by AppKit StatusBarController
    public var onStatusBarNeedsRefresh: (() -> Void)?
    public var onPinModeChanged: ((Bool) -> Void)?
    public var onOpenEditorWindow: ((EventDraft) -> Void)?
    public var onOpenSettingsWindow: (() -> Void)?
    public var onShowItemDetailPopover: ((AgendaItem) -> Void)?

    private var clockTask: Task<Void, Never>?
    private var storeObserverTask: Task<Void, Never>?
    private var refreshDebounceTask: Task<Void, Never>?
    private var holidaySyncTask: Task<[Int], Error>?
    private var reloadGeneration: UInt64 = 0
    private var holidaySyncGeneration: UInt64 = 0

    public init(
        settings: AppSettings? = nil,
        almanac: AlmanacEngine = .shared,
        eventService: EventKitService = EventKitService()
    ) {
        let resolvedSettings = settings ?? AppSettings()
        self.settings = resolvedSettings
        self.almanac = almanac
        self.eventService = eventService

        let today = Calendar.current.startOfDay(for: Date())
        self.selectedDate = today
        self.displayedMonth = Self.firstOfMonth(for: today)
        self.todayAlmanac = almanac.dayInfo(
            for: today,
            isCurrentMonth: true,
            showLunar: resolvedSettings.showLunar,
            showHolidaysAndTerms: resolvedSettings.showHolidaysAndSolarTerms,
            language: resolvedSettings.resolvedLanguage,
            holidayRegion: resolvedSettings.resolvedHolidayRegion
        )

        self.calendarAccess = eventService.calendarAccessState
        self.reminderAccess = eventService.reminderAccessState

        rebuildAllDerivedCaches()
        startEventStoreObserver()
        restartClockLoop()
    }

    public func rebuildAllDerivedCaches() {
        rebuildExternalHolidaysCache()
        rebuildTodayAlmanacCache()
        rebuildMonthGridCache()
        rebuildEventDotsCache()
        rebuildAgendaCache()
    }

    private func rebuildTodayAlmanacCache() {
        let todayStart = Calendar.current.startOfDay(for: currentMinute)
        self.todayAlmanac = almanac.dayInfo(
            for: todayStart,
            isCurrentMonth: true,
            showLunar: settings.showLunar,
            showHolidaysAndTerms: settings.showHolidaysAndSolarTerms,
            language: settings.resolvedLanguage,
            holidayRegion: settings.resolvedHolidayRegion
        ).applyingExternalHoliday(
            externalHolidaysByDay[todayStart],
            showHolidays: settings.showHolidaysAndSolarTerms
        )
    }

    private func rebuildExternalHolidaysCache() {
        let holidayCalIDs = Set(calendarSources.filter(\.isHolidayCalendar).map(\.id))
        self.externalHolidaysByDay = DayAlmanacInfo.extractExternalHolidays(
            from: windowItems,
            holidayCalendarIDs: holidayCalIDs,
            activeRegion: settings.resolvedHolidayRegion
        )
    }

    private func rebuildMonthGridCache() {
        let lang = settings.resolvedLanguage
        let region = settings.resolvedHolidayRegion
        let rawCells = almanac.monthGrid(
            for: displayedMonth,
            firstWeekday: settings.firstWeekday,
            showLunar: settings.showLunar,
            showHolidaysAndTerms: settings.showHolidaysAndSolarTerms,
            language: lang,
            holidayRegion: region
        )
        let cells: [DayAlmanacInfo]
        if settings.showHolidaysAndSolarTerms && !externalHolidaysByDay.isEmpty {
            cells = rawCells.map { cell in
                cell.applyingExternalHoliday(
                    externalHolidaysByDay[cell.date],
                    showHolidays: settings.showHolidaysAndSolarTerms
                )
            }
        } else {
            cells = rawCells
        }
        self.monthCells = cells
        if cells.count == 42 {
            self.monthWeeks = stride(from: 0, to: 42, by: 7).map { Array(cells[$0..<($0 + 7)]) }
        } else {
            self.monthWeeks = []
        }
    }

    private func rebuildEventDotsCache() {
        let updated = AgendaItem.extractEventDotColors(
            from: windowItems,
            showEventDots: settings.showEventDots
        )
        if updated.isEmpty && eventDotColorsByDay.isEmpty { return }
        self.eventDotColorsByDay = updated
    }

    private func rebuildAgendaCache() {
        let cal = Calendar.current
        let anchorStart = cal.startOfDay(for: selectedDate)
        let spanDays = max(settings.agendaDaysCount, 1)

        var sections: [AgendaDaySection] = []
        for offset in 0..<spanDays {
            guard let day = cal.date(byAdding: .day, value: offset, to: anchorStart),
                  let nextDay = cal.date(byAdding: .day, value: 1, to: day) else { continue }

            let dayItems = windowItems.filter { item in
                if item.isAllDay {
                    let s = cal.startOfDay(for: item.startDate)
                    let e = cal.startOfDay(for: max(item.endDate.addingTimeInterval(-1), item.startDate))
                    return day >= s && day <= e
                } else {
                    return (item.startDate >= day && item.startDate < nextDay)
                        || (item.startDate < day && item.endDate > day)
                }
            }

            if !dayItems.isEmpty {
                let info = almanac.dayInfo(
                    for: day,
                    isCurrentMonth: true,
                    showLunar: settings.showLunar,
                    showHolidaysAndTerms: settings.showHolidaysAndSolarTerms,
                    language: settings.resolvedLanguage,
                    holidayRegion: settings.resolvedHolidayRegion
                ).applyingExternalHoliday(
                    externalHolidaysByDay[day],
                    showHolidays: settings.showHolidaysAndSolarTerms
                )
                sections.append(AgendaDaySection(dayInfo: info, items: dayItems))
            }
        }
        self.agendaSections = sections
    }

    public func trimTransientCachesOnIdle() {
        almanac.trimMonthGridCache()
    }

    public func bootstrapPermissionsAndLoad() async {
        calendarAccess = eventService.calendarAccessState
        reminderAccess = eventService.reminderAccessState

        if calendarAccess == .notDetermined {
            let granted = await eventService.requestCalendarAccess()
            calendarAccess = granted ? .authorized : eventService.calendarAccessState
        }

        if settings.includeReminders && reminderAccess == .notDetermined {
            let granted = await eventService.requestReminderAccess()
            reminderAccess = granted ? .authorized : eventService.reminderAccessState
        }

        await reloadEventKitData()
    }

    public func requestCalendarPermissionExplicitly() async {
        let granted = await eventService.requestCalendarAccess()
        calendarAccess = granted ? .authorized : eventService.calendarAccessState
        if calendarAccess == .denied {
            openSystemPrivacySettings(forReminders: false)
        }
        await reloadEventKitData()
    }

    public func requestReminderPermissionExplicitly() async {
        let granted = await eventService.requestReminderAccess()
        reminderAccess = granted ? .authorized : eventService.reminderAccessState
        if reminderAccess == .denied {
            openSystemPrivacySettings(forReminders: true)
        }
        await reloadEventKitData()
    }

    public func openSystemPrivacySettings(forReminders: Bool) {
        let anchor = forReminders ? "Privacy_Reminders" : "Privacy_Calendars"
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: - Lightweight Computed Strings

    public var displayedMonthTitle: String {
        L10n.formatMonthHeader(displayedMonth, language: settings.resolvedLanguage)
    }

    public var selectedDayAlmanac: DayAlmanacInfo {
        let normalized = Calendar.current.startOfDay(for: selectedDate)
        if let cached = monthCells.first(where: { $0.date == normalized }) {
            return cached
        }
        return almanac.dayInfo(
            for: selectedDate,
            isCurrentMonth: true,
            showLunar: settings.showLunar,
            showHolidaysAndTerms: settings.showHolidaysAndSolarTerms,
            language: settings.resolvedLanguage,
            holidayRegion: settings.resolvedHolidayRegion
        ).applyingExternalHoliday(
            externalHolidaysByDay[normalized],
            showHolidays: settings.showHolidaysAndSolarTerms
        )
    }

    public var nextJoinableMeetingItem: AgendaItem? {
        let ref = currentMinute
        let horizon = ref.addingTimeInterval(12 * 3600)
        return windowItems
            .filter { $0.meeting != nil && !$0.isCompletedReminder && $0.endDate > ref && $0.startDate <= horizon }
            .sorted { $0.startDate < $1.startDate }
            .first
    }

    public var menuBarRenderedTitle: String {
        let mode = settings.menuBarDisplayMode
        var parts: [String] = []

        if mode != .iconOnly {
            let clockText = MenuBarFormatRenderer.renderClock(now: now, config: settings.clockConfig)
            if !clockText.isEmpty {
                parts.append(clockText)
            }
        }

        if settings.menuBarShowNextEvent,
           let nextSuffix = MenuBarFormatRenderer.renderNextEventSuffix(
            items: windowItems,
            now: currentMinute,
            language: settings.resolvedLanguage
           ) {
            parts.append(nextSuffix)
        }

        return parts.isEmpty ? "" : parts.joined(separator: "  ")
    }

    public var quickEntryPreview: QuickEntryParseResult {
        QuickEntryParser.parse(
            input: quickEntryText,
            referenceDate: currentMinute,
            selectedDate: selectedDate,
            defaultDurationMinutes: settings.defaultEventDurationMinutes,
            availableCalendars: calendarSources.filter(\.isEditable),
            language: settings.resolvedLanguage
        )
    }

    // MARK: - Navigation & Actions

    public func jumpToToday() {
        let today = Calendar.current.startOfDay(for: Date())
        let monthChanged = (Self.firstOfMonth(for: today) != displayedMonth)
        displayedMonth = Self.firstOfMonth(for: today)
        selectedDate = today
        if monthChanged {
            scheduleEventReload()
        }
    }

    public func selectDate(_ date: Date) {
        let normalized = Calendar.current.startOfDay(for: date)
        let targetMonth = Self.firstOfMonth(for: normalized)
        let monthChanged = (targetMonth != displayedMonth)
        if monthChanged {
            displayedMonth = targetMonth
        }
        selectedDate = normalized
        if monthChanged {
            scheduleEventReload()
        }
    }

    public func moveSelectedDay(by deltaDays: Int) {
        guard let target = Calendar.current.date(byAdding: .day, value: deltaDays, to: selectedDate) else { return }
        selectDate(target)
    }

    public func moveMonth(by deltaMonths: Int) {
        let cal = Calendar.current
        guard let nextMonth = cal.date(byAdding: .month, value: deltaMonths, to: displayedMonth) else { return }
        displayedMonth = Self.firstOfMonth(for: nextMonth)
        if cal.isDate(Date(), equalTo: displayedMonth, toGranularity: .month) {
            selectedDate = cal.startOfDay(for: Date())
        } else {
            selectedDate = displayedMonth
        }
        scheduleEventReload()
    }

    public func jumpToYearMonth(year: Int, month: Int) {
        var comps = DateComponents()
        comps.year = min(max(year, 1970), 2100)
        comps.month = min(max(month, 1), 12)
        comps.day = 1
        guard let date = Calendar.current.date(from: comps) else { return }
        displayedMonth = date
        selectedDate = date
        scheduleEventReload()
    }

    public func togglePinMode() {
        isPinned.toggle()
        onPinModeChanged?(isPinned)
    }

    public func joinMeeting(_ meeting: DetectedMeeting) {
        NSWorkspace.shared.open(meeting.url)
    }

    public func openLocationInMaps(_ location: String) {
        if let url = MeetingLinkDetector.appleMapsURL(for: location) {
            NSWorkspace.shared.open(url)
        }
    }

    public func joinNextUpcomingMeeting() {
        if let meeting = nextJoinableMeetingItem?.meeting {
            joinMeeting(meeting)
        }
    }

    public func openNewEventEditor(prefillFromQuickEntry: Bool = false) {
        let draft: EventDraft
        if prefillFromQuickEntry && !quickEntryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let parsed = quickEntryPreview
            let calID = parsed.matchedCalendar?.id ?? preferredDefaultCalendarID(isReminder: parsed.isReminder)
            draft = EventDraft(
                isReminder: parsed.isReminder,
                title: parsed.cleanTitle,
                isAllDay: parsed.isAllDay,
                startDate: parsed.startDate,
                endDate: parsed.endDate,
                calendarID: calID,
                alertMinutesBefore: 15,
                recurrenceOption: parsed.recurrenceOption
            )
        } else {
            let cal = Calendar.current
            let currentHour = cal.component(.hour, from: now)
            var sComps = cal.dateComponents([.year, .month, .day], from: selectedDate)
            sComps.hour = min(currentHour + 1, 23)
            sComps.minute = 0
            let start = cal.date(from: sComps) ?? selectedDate
            let end = start.addingTimeInterval(Double(settings.defaultEventDurationMinutes * 60))

            draft = EventDraft(
                isReminder: false,
                title: "",
                isAllDay: false,
                startDate: start,
                endDate: end,
                calendarID: preferredDefaultCalendarID(isReminder: false),
                alertMinutesBefore: 15
            )
        }

        activeEditorDraft = draft
        onOpenEditorWindow?(draft)
    }

    public func openEditWindow(for item: AgendaItem) {
        let draft = EventDraft(
            editingEntityID: item.entityIdentifier,
            originalStartDate: item.startDate,
            isRecurring: item.isRecurring,
            isReminder: item.isReminder,
            title: item.title,
            location: item.location ?? "",
            isAllDay: item.isAllDay,
            startDate: item.startDate,
            endDate: item.endDate,
            calendarID: item.calendarID,
            alertMinutesBefore: item.alertMinutesBefore,
            recurrenceOption: item.recurrenceOption,
            recurrenceEndDate: item.recurrenceEndDate,
            urlString: item.url?.absoluteString ?? "",
            notes: item.notes ?? ""
        )
        activeEditorDraft = draft
        onOpenEditorWindow?(draft)
    }

    public func submitQuickEntryDirectly() async -> Bool {
        let trimmed = quickEntryText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        let parsed = quickEntryPreview
        let calID = parsed.matchedCalendar?.id ?? preferredDefaultCalendarID(isReminder: parsed.isReminder)

        let draft = EventDraft(
            isReminder: parsed.isReminder,
            title: parsed.cleanTitle,
            isAllDay: parsed.isAllDay,
            startDate: parsed.startDate,
            endDate: parsed.endDate,
            calendarID: calID,
            alertMinutesBefore: 15,
            recurrenceOption: parsed.recurrenceOption
        )

        do {
            try eventService.saveDraft(draft)
            quickEntryText = ""
            isQuickEntryVisible = false
            clearErrorBanner()
            selectDate(parsed.startDate)
            await reloadEventKitData()
            return true
        } catch {
            recordError(error)
            return false
        }
    }

    public func saveEditorDraft(_ draft: EventDraft) async -> Bool {
        do {
            try eventService.saveDraft(draft)
            clearErrorBanner()
            activeEditorDraft = nil
            await reloadEventKitData()
            return true
        } catch {
            recordError(error)
            return false
        }
    }

    public func toggleReminder(_ item: AgendaItem) async {
        do {
            try eventService.toggleReminderCompletion(item)
            clearErrorBanner()
            await reloadEventKitData()
        } catch {
            recordError(error)
        }
    }

    public func setQuickAlert(for item: AgendaItem, minutesBefore: Int?) async {
        do {
            try eventService.updateQuickAlert(for: item, minutesBefore: minutesBefore)
            clearErrorBanner()
            await reloadEventKitData()
            if let refreshed = windowItems.first(where: { $0.id == item.id }) {
                activeDetailItem = refreshed
            }
        } catch {
            recordError(error)
        }
    }

    public func deleteAgendaItem(_ item: AgendaItem, scope: RecurrenceDeleteScope = .singleOccurrence) async {
        do {
            try eventService.deleteItem(item, scope: scope)
            clearErrorBanner()
            if activeDetailItem?.id == item.id {
                activeDetailItem = nil
            }
            await reloadEventKitData()
        } catch {
            recordError(error)
        }
    }

    public func toggleCalendarVisibility(id: String) {
        if settings.hiddenCalendarIDs.contains(id) {
            settings.hiddenCalendarIDs.remove(id)
        } else {
            settings.hiddenCalendarIDs.insert(id)
        }
        scheduleEventReload()
    }

    public func resetHolidaySyncStateOnRegionChange() {
        holidaySyncTask?.cancel()
        holidaySyncTask = nil
        holidaySyncGeneration &+= 1
        isSyncingHolidays = false
        holidaySyncStatusMessage = nil
    }

    public func syncLatestHolidays() async {
        guard !isSyncingHolidays else { return }
        let lang = settings.resolvedLanguage
        let region = settings.resolvedHolidayRegion
        guard region != .none else { return }

        holidaySyncTask?.cancel()
        holidaySyncGeneration &+= 1
        let gen = holidaySyncGeneration
        isSyncingHolidays = true
        holidaySyncStatusMessage = L10n.formatHolidaySyncInProgress(region: region, language: lang)
        let currentYear = Calendar.current.component(.year, from: Date())
        let targetYears = [currentYear, currentYear + 1]
        let almanacRef = self.almanac

        let task = Task<[Int], Error> {
            if region == .cn {
                return try await almanacRef.syncHolidayDataFromUpstream(years: targetYears)
            } else {
                return try await GlobalHolidayEngine.shared.syncFromUpstream(region: region, years: targetYears)
            }
        }
        holidaySyncTask = task

        do {
            let synced = try await task.value
            guard gen == holidaySyncGeneration && settings.resolvedHolidayRegion == region && !Task.isCancelled else {
                return
            }
            if !synced.isEmpty {
                almanac.invalidateCache()
                rebuildAllDerivedCaches()
            }
            if synced.isEmpty {
                holidaySyncStatusMessage = L10n.formatHolidaySyncUpToDate(region: region, language: settings.resolvedLanguage)
            } else {
                holidaySyncStatusMessage = L10n.formatHolidaySyncSuccess(years: synced, language: settings.resolvedLanguage)
            }
        } catch is CancellationError {
            return
        } catch {
            guard gen == holidaySyncGeneration && settings.resolvedHolidayRegion == region else {
                return
            }
            holidaySyncStatusMessage = L10n.formatHolidaySyncFailure(
                error: error.localizedDescription,
                region: region,
                language: settings.resolvedLanguage
            )
        }
        if gen == holidaySyncGeneration {
            holidaySyncTask = nil
            isSyncingHolidays = false
        }
    }

    public func checkForUpdates() async {
        guard updateCheckStatus != .checking else { return }
        updateCheckStatus = .checking
        updateCheckStatus = await UpdateChecker.checkLatestRelease()
    }

    public func handleURLScheme(_ url: URL) {
        guard url.scheme?.lowercased() == "toki" else { return }
        let host = url.host?.lowercased() ?? ""
        let rawPath = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")).removingPercentEncoding ?? ""

        if host == "today" || rawPath.lowercased() == "today" {
            jumpToToday()
            return
        }
        if rawPath.lowercased() == "tomorrow" {
            if let tmr = Calendar.current.date(byAdding: .day, value: 1, to: Date()) {
                selectDate(tmr)
            }
            return
        }

        if host == "date" && !rawPath.isEmpty {
            let isoFormatter = DateFormatter()
            isoFormatter.dateFormat = "yyyy-MM-dd"
            if let exact = isoFormatter.date(from: rawPath) {
                selectDate(exact)
                return
            }

            if let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue) {
                let range = NSRange(rawPath.startIndex..<rawPath.endIndex, in: rawPath)
                if let detected = detector.firstMatch(in: rawPath, options: [], range: range)?.date {
                    selectDate(detected)
                    return
                }
            }

            let parsed = QuickEntryParser.parse(
                input: "跳转 \(rawPath)",
                referenceDate: Date(),
                language: settings.resolvedLanguage
            )
            if parsed.hasRecognizedInstructions {
                selectDate(parsed.startDate)
            }
        }
    }

    // MARK: - Monotonic Generation-Guarded Async Reload & Debounced EventKit Observer

    public func scheduleEventReload() {
        refreshDebounceTask?.cancel()
        refreshDebounceTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(90))
            guard !Task.isCancelled, let self else { return }
            await self.reloadEventKitData()
        }
    }

    public func reloadEventKitData() async {
        reloadGeneration &+= 1
        let gen = reloadGeneration
        let lang = settings.resolvedLanguage

        calendarAccess = eventService.calendarAccessState
        reminderAccess = eventService.reminderAccessState
        calendarSources = eventService.availableCalendars(
            includeReminders: settings.includeReminders,
            language: lang
        )

        let cal = Calendar.current
        let cells = monthCells
        let gridStart = cells.first?.date ?? displayedMonth
        let gridEnd = cells.last.flatMap { cal.date(byAdding: .day, value: 1, to: $0.date) }
            ?? displayedMonth.addingTimeInterval(42 * 86_400)

        let agendaEnd = cal.date(byAdding: .day, value: max(settings.agendaDaysCount, 7) + 2, to: selectedDate)
            ?? gridEnd
        let displayedStart = min(gridStart, selectedDate)
        let displayedEnd = max(gridEnd, agendaEnd)

        let todayStart = cal.startOfDay(for: Date())
        let currentMonthAnchor = Self.firstOfMonth(for: todayStart)
        let liveStart = min(
            cal.date(byAdding: .day, value: -7, to: currentMonthAnchor) ?? currentMonthAnchor,
            todayStart
        )
        let liveEnd = max(
            cal.date(byAdding: .day, value: 42, to: currentMonthAnchor) ?? todayStart.addingTimeInterval(35 * 86_400),
            todayStart.addingTimeInterval(7 * 86_400)
        )

        let hiddenIDs = settings.hiddenCalendarIDs
        let includeRem = settings.includeReminders

        let mergedStart = min(displayedStart, liveStart)
        let mergedEnd = max(displayedEnd, liveEnd)
        let items: [AgendaItem]

        // Merge into 1 query when within 180 days; split into 2 bounded queries on multi-year jumps (e.g. 2015) to avoid EventKit's 4-year truncation
        if mergedEnd.timeIntervalSince(mergedStart) <= 180 * 86_400 {
            items = await eventService.fetchAgendaItems(
                from: mergedStart,
                to: mergedEnd,
                hiddenCalendarIDs: hiddenIDs,
                includeReminders: includeRem,
                language: lang
            )
        } else {
            async let displayedBatch = eventService.fetchAgendaItems(
                from: displayedStart,
                to: displayedEnd,
                hiddenCalendarIDs: hiddenIDs,
                includeReminders: includeRem,
                language: lang
            )
            async let liveBatch = eventService.fetchAgendaItems(
                from: liveStart,
                to: liveEnd,
                hiddenCalendarIDs: hiddenIDs,
                includeReminders: includeRem,
                language: lang
            )
            let (dItems, lItems) = await (displayedBatch, liveBatch)
            var seen = Set<String>()
            var combined: [AgendaItem] = []
            combined.reserveCapacity(dItems.count + lItems.count)
            for item in dItems + lItems where seen.insert(item.id).inserted {
                combined.append(item)
            }
            items = combined.sorted { lhs, rhs in
                if lhs.isAllDay != rhs.isAllDay { return lhs.isAllDay && !rhs.isAllDay }
                if lhs.startDate != rhs.startDate { return lhs.startDate < rhs.startDate }
                return lhs.title < rhs.title
            }
        }

        // Drop stale out-of-order responses from rapid month flipping
        guard gen == self.reloadGeneration else { return }
        self.windowItems = items
        onStatusBarNeedsRefresh?()
    }

    private func handlePopoverWillShow() {
        now = Date()
        if !settings.rememberLastMonth {
            let today = Calendar.current.startOfDay(for: now)
            displayedMonth = Self.firstOfMonth(for: today)
            selectedDate = today
        } else {
            rebuildAllDerivedCaches()
        }
        scheduleEventReload()
    }

    private func preferredDefaultCalendarID(isReminder: Bool) -> String? {
        if isReminder {
            return eventService.defaultReminderCalendarID()
                ?? calendarSources.first(where: { $0.isReminderList && $0.isEditable })?.id
        }
        if !settings.defaultCalendarID.isEmpty,
           calendarSources.contains(where: { $0.id == settings.defaultCalendarID && !$0.isReminderList && $0.isEditable }) {
            return settings.defaultCalendarID
        }
        return eventService.defaultEventCalendarID()
            ?? calendarSources.first(where: { !$0.isReminderList && $0.isEditable })?.id
    }

    private func startEventStoreObserver() {
        storeObserverTask?.cancel()
        storeObserverTask = Task { @MainActor [weak self] in
            let notifications = NotificationCenter.default.notifications(named: .EKEventStoreChanged)
            for await _ in notifications {
                guard !Task.isCancelled, let self else { break }
                self.refreshDebounceTask?.cancel()
                self.refreshDebounceTask = Task { @MainActor [weak self] in
                    try? await Task.sleep(for: .milliseconds(250))
                    guard !Task.isCancelled, let self else { return }
                    await self.reloadEventKitData()
                }
            }
        }
    }

    // MARK: - Zero-Waste Adaptive Wall-Clock Scheduler

    public func restartClockLoop() {
        clockTask?.cancel()

        clockTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                guard let self else { break }
                let current = Date()
                let sleepDuration = self.computeNextSleepInterval(at: current)

                try? await Task.sleep(for: .milliseconds(Int(sleepDuration * 1000)))
                guard !Task.isCancelled else { break }
                let previousMinute = self.currentMinute
                self.now = Date()
                let menuNeedsSeconds = (self.settings.menuBarDisplayMode != .iconOnly) && self.settings.clockConfig.requiresPerSecondTick
                if menuNeedsSeconds || self.currentMinute != previousMinute {
                    self.onStatusBarNeedsRefresh?()
                }
            }
        }
    }

    private func computeNextSleepInterval(at current: Date) -> Double {
        let menuNeedsSeconds = (settings.menuBarDisplayMode != .iconOnly) && settings.clockConfig.requiresPerSecondTick
        let panelNeedsSeconds = isPopoverShown && settings.showPanelHeaderClock && (Self.userHIDIdleSeconds() < 45.0)

        if menuNeedsSeconds || panelNeedsSeconds {
            let frac = current.timeIntervalSince1970.truncatingRemainder(dividingBy: 1.0)
            return max(1.005 - frac, 0.05)
        }

        // Icon-only mode without next-event ticker or active desktop widget only needs to wake at midnight!
        if !isPopoverShown && !settings.showDesktopWidget && settings.menuBarDisplayMode == .iconOnly && !settings.menuBarShowNextEvent {
            let cal = Calendar.current
            if let nextMidnight = cal.nextDate(
                after: current,
                matching: DateComponents(hour: 0, minute: 0, second: 1),
                matchingPolicy: .nextTime
            ) {
                return min(max(nextMidnight.timeIntervalSince(current), 60.0), 3600.0)
            }
        }

        // Minute-aligned sleep (:00.02s) -> ~0.0% idle CPU and 0 idle wakeups/sec
        let secsIntoMinute = current.timeIntervalSince1970.truncatingRemainder(dividingBy: 60.0)
        return max(60.02 - secsIntoMinute, 0.2)
    }

    nonisolated private static func userHIDIdleSeconds() -> Double {
        let types: [CGEventType] = [.mouseMoved, .leftMouseDown, .keyDown, .scrollWheel]
        var minIdle = Double.greatestFiniteMagnitude
        for t in types {
            let s = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: t)
            if s >= 0 && s < minIdle { minIdle = s }
        }
        return minIdle == .greatestFiniteMagnitude ? 0 : minIdle
    }

    private static func minuteBucket(for date: Date) -> Date {
        let ts = floor(date.timeIntervalSince1970 / 60.0) * 60.0
        return Date(timeIntervalSince1970: ts)
    }

    private static func firstOfMonth(for date: Date) -> Date {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: date)
        return cal.date(from: DateComponents(year: comps.year, month: comps.month, day: 1)) ?? date
    }
}
