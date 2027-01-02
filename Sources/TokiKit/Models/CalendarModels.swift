import Foundation
import SwiftUI

public struct RGBColor: Sendable, Equatable, Hashable, Codable {
    public let red: Double
    public let green: Double
    public let blue: Double

    public init(red: Double, green: Double, blue: Double) {
        self.red = min(max(red, 0), 1)
        self.green = min(max(green, 0), 1)
        self.blue = min(max(blue, 0), 1)
    }

    public var swiftUIColor: Color {
        Color(red: red, green: green, blue: blue)
    }

    public static let coralAccent = RGBColor(red: 0.91, green: 0.33, blue: 0.27)
    public static let holidayGreen = RGBColor(red: 0.33, green: 0.72, blue: 0.29)
    public static let workdayAmber = RGBColor(red: 0.95, green: 0.61, blue: 0.11)
    public static let defaultBlue = RGBColor(red: 0.22, green: 0.52, blue: 0.96)
}

public enum StatutoryBadge: String, Sendable, Equatable, Codable {
    case offDay = "休"
    case workDay = "班"
}

public enum SubtitleKind: Sendable, Equatable {
    case festival
    case solarTerm
    case lunarMonthStart
    case lunarDay
}

public struct DayAlmanacInfo: Sendable, Equatable, Identifiable {
    public var id: Date { date }
    public let date: Date
    public let dayNumber: Int
    public let isCurrentMonth: Bool
    public let isWeekend: Bool
    public let isoWeekNumber: Int
    public let lunarMonthName: String
    public let lunarDayName: String
    public let lunarFullText: String
    public let ganZhiZodiacYear: String
    public let solarTerm: String?
    public let festivalName: String?
    public let statutoryBadge: StatutoryBadge?
    public let subtitle: String
    public let subtitleKind: SubtitleKind

    public init(
        date: Date,
        dayNumber: Int,
        isCurrentMonth: Bool,
        isWeekend: Bool,
        isoWeekNumber: Int,
        lunarMonthName: String,
        lunarDayName: String,
        lunarFullText: String,
        ganZhiZodiacYear: String,
        solarTerm: String?,
        festivalName: String?,
        statutoryBadge: StatutoryBadge?,
        subtitle: String,
        subtitleKind: SubtitleKind
    ) {
        self.date = date
        self.dayNumber = dayNumber
        self.isCurrentMonth = isCurrentMonth
        self.isWeekend = isWeekend
        self.isoWeekNumber = isoWeekNumber
        self.lunarMonthName = lunarMonthName
        self.lunarDayName = lunarDayName
        self.lunarFullText = lunarFullText
        self.ganZhiZodiacYear = ganZhiZodiacYear
        self.solarTerm = solarTerm
        self.festivalName = festivalName
        self.statutoryBadge = statutoryBadge
        self.subtitle = subtitle
        self.subtitleKind = subtitleKind
    }

    public func withOverrideFestivalSubtitle(_ holidayTitle: String) -> DayAlmanacInfo {
        let trimmed = holidayTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return self }
        return DayAlmanacInfo(
            date: date,
            dayNumber: dayNumber,
            isCurrentMonth: isCurrentMonth,
            isWeekend: isWeekend,
            isoWeekNumber: isoWeekNumber,
            lunarMonthName: lunarMonthName,
            lunarDayName: lunarDayName,
            lunarFullText: lunarFullText,
            ganZhiZodiacYear: ganZhiZodiacYear,
            solarTerm: solarTerm,
            festivalName: trimmed,
            statutoryBadge: statutoryBadge,
            subtitle: trimmed,
            subtitleKind: .festival
        )
    }

    private static let statutoryBridgeMarkers: [String] = [
        "(休)", "（休）", "[休]", "【休】",
        "(班)", "（班）", "[班]", "【班】",
        "(休假)", "（休假）", "(放假)", "（放假）",
        "(补假)", "（补假）", "(補假)", "（補假）", "补假", "補假",
        "(补班)", "（补班）", "(補班)", "（補班）", "补班", "補班",
        "(调休)", "（调休）", "(調休)", "（調休）", "调休", "調休",
        "(上班)", "（上班）", "(工作日)", "（工作日）",
        "補行上班", "調整上班", "調整放假", "补行上班", "调休上班",
        "(workday)", "(make-up workday)", "(makeup workday)",
        "(holiday)", "(off)", "(in lieu)", "(substitute)"
    ]

    public static func isStatutoryBridgeAnnotation(_ title: String) -> Bool {
        let lower = title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !lower.isEmpty else { return false }
        return statutoryBridgeMarkers.contains { lower.contains($0) }
    }

    public func applyingExternalHoliday(
        _ holidayTitle: String?,
        showHolidays: Bool
    ) -> DayAlmanacInfo {
        guard showHolidays,
              let raw = holidayTitle?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else {
            return self
        }
        // Never duplicate statutory off/workday bridge annotations (e.g. Apple Chinese Holidays "元旦 (休)", "春节 (班)")
        if Self.isStatutoryBridgeAnnotation(raw) {
            return self
        }
        // Never overwrite Toki's own localized festival or astronomical solar term
        let shouldApply = subtitle.isEmpty
            || subtitleKind == .lunarDay
            || subtitleKind == .lunarMonthStart
        guard shouldApply else { return self }
        return withOverrideFestivalSubtitle(raw)
    }

    public static func extractExternalHolidays(
        from items: [AgendaItem],
        holidayCalendarIDs: Set<String> = [],
        activeRegion: HolidayRegion? = nil,
        calendar: Calendar = .current
    ) -> [Date: String] {
        let resolvedActive: HolidayRegion? = {
            guard let activeRegion else { return nil }
            let r = activeRegion.resolved
            return r == .none ? nil : r
        }()
        var map: [Date: String] = [:]
        for item in items where item.isAllDay && (item.isHolidayEvent || holidayCalendarIDs.contains(item.calendarID)) {
            if let resolvedActive,
               let calendarRegion = HolidayRegion.inferFromHolidayCalendarTitle(item.calendarTitle),
               calendarRegion != resolvedActive {
                continue
            }
            if isStatutoryBridgeAnnotation(item.title) {
                continue
            }
            let startDay = calendar.startOfDay(for: item.startDate)
            let endDay = calendar.startOfDay(for: max(item.endDate.addingTimeInterval(-1), item.startDate))
            var cursor = startDay
            var guardCount = 0
            while cursor <= endDay && guardCount < 14 {
                if map[cursor] == nil {
                    map[cursor] = item.title
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
                cursor = next
                guardCount += 1
            }
        }
        return map
    }
}

public enum MeetingService: String, Sendable, Equatable, CaseIterable {
    case tencentMeeting
    case feishu
    case dingTalk
    case teams
    case zoom
    case googleMeet
    case webex

    public var symbolName: String {
        switch self {
        case .tencentMeeting, .zoom, .googleMeet, .webex:
            return "video.fill"
        case .feishu:
            return "sparkles.tv.fill"
        case .dingTalk, .teams:
            return "person.2.wave.2.fill"
        }
    }
}

public struct DetectedMeeting: Sendable, Equatable {
    public let service: MeetingService
    public let url: URL

    public init(service: MeetingService, url: URL) {
        self.service = service
        self.url = url
    }
}

public enum EventRecurrenceRuleOption: String, CaseIterable, Sendable, Equatable, Identifiable, Codable {
    case none
    case daily
    case weekdays
    case weekly
    case biweekly
    case monthly
    case yearly
    case customPreserved

    public var id: String { rawValue }

    public static var selectableCases: [EventRecurrenceRuleOption] {
        [.none, .daily, .weekdays, .weekly, .biweekly, .monthly, .yearly]
    }
}

public enum AttendeeResponseStatus: String, Sendable, Equatable, Codable {
    case accepted
    case tentative
    case declined
    case pending

    public var symbolName: String {
        switch self {
        case .accepted: return "checkmark.circle.fill"
        case .tentative: return "questionmark.circle.fill"
        case .declined: return "xmark.circle.fill"
        case .pending: return "clock.fill"
        }
    }

    public var sortRank: Int {
        switch self {
        case .accepted: return 0
        case .tentative: return 1
        case .pending: return 2
        case .declined: return 3
        }
    }
}

public struct EventAttendeeInfo: Sendable, Equatable, Identifiable {
    public let id: String
    public let name: String
    public let email: String?
    public let status: AttendeeResponseStatus
    public let isOrganizer: Bool
    public let isCurrentUser: Bool

    public init(
        id: String,
        name: String,
        email: String? = nil,
        status: AttendeeResponseStatus,
        isOrganizer: Bool = false,
        isCurrentUser: Bool = false
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.status = status
        self.isOrganizer = isOrganizer
        self.isCurrentUser = isCurrentUser
    }
}

public enum TokiWidgetSize: String, CaseIterable, Sendable, Equatable, Identifiable, Codable {
    case small
    case medium
    case large

    public var id: String { rawValue }

    public var pointSize: CGSize {
        switch self {
        case .small: return CGSize(width: 170, height: 170)
        case .medium: return CGSize(width: 356, height: 170)
        case .large: return CGSize(width: 356, height: 372)
        }
    }
}

public struct CalendarSourceInfo: Sendable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let accountName: String
    public let color: RGBColor
    public let isReminderList: Bool
    public let isEditable: Bool
    public let isHolidayCalendar: Bool

    public init(
        id: String,
        title: String,
        accountName: String,
        color: RGBColor,
        isReminderList: Bool,
        isEditable: Bool,
        isHolidayCalendar: Bool = false
    ) {
        self.id = id
        self.title = title
        self.accountName = accountName
        self.color = color
        self.isReminderList = isReminderList
        self.isEditable = isEditable
        self.isHolidayCalendar = isHolidayCalendar
    }
}

public struct AgendaItem: Sendable, Equatable, Identifiable {
    public enum Kind: Sendable, Equatable {
        case event
        case reminder(isCompleted: Bool)
    }

    public let id: String
    public let entityIdentifier: String
    public let kind: Kind
    public let title: String
    public let calendarID: String
    public let calendarTitle: String
    public let color: RGBColor
    public let startDate: Date
    public let endDate: Date
    public let isAllDay: Bool
    public let isRecurring: Bool
    public let recurrenceOption: EventRecurrenceRuleOption
    public let recurrenceEndDate: Date?
    public let location: String?
    public let notes: String?
    public let url: URL?
    public let meeting: DetectedMeeting?
    public let alertMinutesBefore: Int?
    public let attendees: [EventAttendeeInfo]
    public let isHolidayEvent: Bool

    public init(
        id: String,
        entityIdentifier: String,
        kind: Kind,
        title: String,
        calendarID: String,
        calendarTitle: String,
        color: RGBColor,
        startDate: Date,
        endDate: Date,
        isAllDay: Bool,
        isRecurring: Bool,
        recurrenceOption: EventRecurrenceRuleOption = .none,
        recurrenceEndDate: Date? = nil,
        location: String?,
        notes: String?,
        url: URL?,
        meeting: DetectedMeeting?,
        alertMinutesBefore: Int?,
        attendees: [EventAttendeeInfo] = [],
        isHolidayEvent: Bool = false
    ) {
        self.id = id
        self.entityIdentifier = entityIdentifier
        self.kind = kind
        self.title = title
        self.calendarID = calendarID
        self.calendarTitle = calendarTitle
        self.color = color
        self.startDate = startDate
        self.endDate = endDate
        self.isAllDay = isAllDay
        self.isRecurring = isRecurring
        self.recurrenceOption = recurrenceOption
        self.recurrenceEndDate = recurrenceEndDate
        self.location = location
        self.notes = notes
        self.url = url
        self.meeting = meeting
        self.alertMinutesBefore = alertMinutesBefore
        self.attendees = attendees
        self.isHolidayEvent = isHolidayEvent
    }

    public var isReminder: Bool {
        if case .reminder = kind { return true }
        return false
    }

    public var isCompletedReminder: Bool {
        if case .reminder(let completed) = kind { return completed }
        return false
    }

    public func localizedDurationText(in language: ResolvedLanguage) -> String {
        let s = L10n.strings(for: language)
        if isAllDay { return s.allDay }
        if isReminder { return s.reminderShort }
        let minutes = max(Int(round(endDate.timeIntervalSince(startDate) / 60.0)), 0)
        return L10n.formatDuration(minutes: minutes, language: language)
    }

    public func isOngoing(at now: Date) -> Bool {
        guard !isAllDay, !isReminder else { return false }
        return startDate <= now && endDate > now
    }

    public func minutesUntilStart(from now: Date) -> Int {
        Int(ceil(startDate.timeIntervalSince(now) / 60.0))
    }

    public static func extractEventDotColors(
        from items: [AgendaItem],
        showEventDots: Bool,
        calendar: Calendar = .current
    ) -> [Date: [RGBColor]] {
        guard showEventDots else { return [:] }
        var map: [Date: [RGBColor]] = [:]
        map.reserveCapacity(32)

        for item in items where !item.isCompletedReminder {
            let startDay = calendar.startOfDay(for: item.startDate)
            let endDay = calendar.startOfDay(for: max(item.endDate.addingTimeInterval(-1), item.startDate))
            var cursor = startDay
            var guardCount = 0
            while cursor <= endDay && guardCount < 45 {
                var arr = map[cursor] ?? []
                if arr.count < 3 && !arr.contains(item.color) {
                    arr.append(item.color)
                    map[cursor] = arr
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
                cursor = next
                guardCount += 1
            }
        }
        return map
    }

    public static func upcomingWidgetItems(
        from items: [AgendaItem],
        referenceNow: Date,
        calendar: Calendar = .current,
        limit: Int = 5
    ) -> [AgendaItem] {
        let todayStart = calendar.startOfDay(for: referenceNow)
        let horizon = todayStart.addingTimeInterval(2 * 86_400)
        let filtered = items
            .filter { !$0.isCompletedReminder && !$0.isHolidayEvent && $0.endDate > referenceNow && $0.startDate < horizon }
            .sorted { lhs, rhs in
                let lhsDay = max(calendar.startOfDay(for: lhs.startDate), todayStart)
                let rhsDay = max(calendar.startOfDay(for: rhs.startDate), todayStart)
                if lhsDay != rhsDay {
                    return lhsDay < rhsDay
                }
                if lhs.isAllDay != rhs.isAllDay {
                    return !lhs.isAllDay
                }
                return lhs.startDate < rhs.startDate
            }
        return Array(filtered.prefix(limit))
    }
}

public enum RecurrenceDeleteScope: Sendable, Equatable {
    case singleOccurrence
    case futureOccurrences
}

public struct EventDraft: Sendable, Equatable {
    public var editingEntityID: String?
    public var originalStartDate: Date?
    public var isRecurring: Bool
    public var isReminder: Bool
    public var title: String
    public var location: String
    public var isAllDay: Bool
    public var startDate: Date
    public var endDate: Date
    public var calendarID: String?
    public var alertMinutesBefore: Int?
    public var recurrenceOption: EventRecurrenceRuleOption
    public var recurrenceEndDate: Date?
    public var urlString: String
    public var notes: String

    public init(
        editingEntityID: String? = nil,
        originalStartDate: Date? = nil,
        isRecurring: Bool = false,
        isReminder: Bool = false,
        title: String = "",
        location: String = "",
        isAllDay: Bool = false,
        startDate: Date = Date(),
        endDate: Date = Date().addingTimeInterval(3600),
        calendarID: String? = nil,
        alertMinutesBefore: Int? = 15,
        recurrenceOption: EventRecurrenceRuleOption = .none,
        recurrenceEndDate: Date? = nil,
        urlString: String = "",
        notes: String = ""
    ) {
        self.editingEntityID = editingEntityID
        self.originalStartDate = originalStartDate
        self.isRecurring = isRecurring
        self.isReminder = isReminder
        self.title = title
        self.location = location
        self.isAllDay = isAllDay
        self.startDate = startDate
        self.endDate = endDate
        self.calendarID = calendarID
        self.alertMinutesBefore = alertMinutesBefore
        self.recurrenceOption = recurrenceOption
        self.recurrenceEndDate = recurrenceEndDate
        self.urlString = urlString
        self.notes = notes
    }
}
