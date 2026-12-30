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
}

public enum MeetingService: String, Sendable, Equatable, CaseIterable {
    case tencentMeeting
    case feishu
    case dingTalk
    case teams
    case zoom
    case googleMeet
    case webex

    public var displayName: String {
        switch self {
        case .tencentMeeting: return "腾讯会议"
        case .feishu: return "飞书会议"
        case .dingTalk: return "钉钉会议"
        case .teams: return "Microsoft Teams"
        case .zoom: return "Zoom"
        case .googleMeet: return "Google Meet"
        case .webex: return "Webex"
        }
    }

    public var shortLabel: String {
        switch self {
        case .tencentMeeting: return "腾讯"
        case .feishu: return "飞书"
        case .dingTalk: return "钉钉"
        case .teams: return "Teams"
        case .zoom: return "Zoom"
        case .googleMeet: return "Meet"
        case .webex: return "Webex"
        }
    }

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

public struct CalendarSourceInfo: Sendable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let accountName: String
    public let color: RGBColor
    public let isReminderList: Bool
    public let isEditable: Bool

    public init(
        id: String,
        title: String,
        accountName: String,
        color: RGBColor,
        isReminderList: Bool,
        isEditable: Bool
    ) {
        self.id = id
        self.title = title
        self.accountName = accountName
        self.color = color
        self.isReminderList = isReminderList
        self.isEditable = isEditable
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
    public let location: String?
    public let notes: String?
    public let url: URL?
    public let meeting: DetectedMeeting?
    public let alertMinutesBefore: Int?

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
        location: String?,
        notes: String?,
        url: URL?,
        meeting: DetectedMeeting?,
        alertMinutesBefore: Int?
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
        self.location = location
        self.notes = notes
        self.url = url
        self.meeting = meeting
        self.alertMinutesBefore = alertMinutesBefore
    }

    public var isReminder: Bool {
        if case .reminder = kind { return true }
        return false
    }

    public var isCompletedReminder: Bool {
        if case .reminder(let completed) = kind { return completed }
        return false
    }

    public var durationText: String {
        if isAllDay { return "全天" }
        if isReminder { return "待办" }
        let minutes = max(Int(round(endDate.timeIntervalSince(startDate) / 60.0)), 0)
        if minutes == 0 { return "" }
        if minutes < 60 { return "\(minutes)分钟" }
        let hours = minutes / 60
        let rem = minutes % 60
        if rem == 0 { return "\(hours)小时" }
        if rem == 30 { return "\(hours).5小时" }
        return "\(hours)小时\(rem)分"
    }

    public func isOngoing(at now: Date) -> Bool {
        guard !isAllDay, !isReminder else { return false }
        return startDate <= now && endDate > now
    }

    public func minutesUntilStart(from now: Date) -> Int {
        Int(ceil(startDate.timeIntervalSince(now) / 60.0))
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
        self.urlString = urlString
        self.notes = notes
    }
}
