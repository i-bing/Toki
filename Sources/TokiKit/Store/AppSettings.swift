import AppKit
import Carbon
import Foundation
import Observation
import ServiceManagement
import SwiftUI

public enum AppearanceMode: String, CaseIterable, Sendable, Identifiable {
    case light
    case dark
    case system

    public var id: String { rawValue }

    public func label(in strings: L10nStrings) -> String {
        switch self {
        case .light: return strings.themeLight
        case .dark: return strings.themeDark
        case .system: return strings.themeSystem
        }
    }

    public var nsAppearance: NSAppearance? {
        switch self {
        case .light: return NSAppearance(named: .aqua)
        case .dark: return NSAppearance(named: .darkAqua)
        case .system: return nil
        }
    }
}

public enum PopoverMaterialOption: String, CaseIterable, Sendable, Identifiable {
    case ultraThin
    case thin
    case regular
    case thick
    case opaque

    public var id: String { rawValue }

    public func label(in language: ResolvedLanguage) -> String {
        L10n.materialName(self, language: language)
    }

    public var nsMaterial: NSVisualEffectView.Material {
        switch self {
        case .ultraThin: return .hudWindow
        case .thin: return .popover
        case .regular: return .menu
        case .thick: return .sidebar
        case .opaque: return .windowBackground
        }
    }

    public var swiftUIMaterial: Material {
        switch self {
        case .ultraThin: return .ultraThinMaterial
        case .thin: return .thinMaterial
        case .regular: return .regularMaterial
        case .thick, .opaque: return .thickMaterial
        }
    }
}

public enum WeekdaySymbolStyle: String, CaseIterable, Sendable, Identifiable {
    case zhouChinese   // Localized short (e.g. 周日..周六, Sun..Sat, So..Sa)
    case shortChinese  // Localized very-short (e.g. 日..六, S..S, 月..日)
    case englishShort  // Always English Sun..Sat

    public var id: String { rawValue }

    public func label(in strings: L10nStrings) -> String {
        switch self {
        case .zhouChinese: return strings.weekdayStyleShort
        case .shortChinese: return strings.weekdayStyleVeryShort
        case .englishShort: return strings.weekdayStyleEnglish
        }
    }

    public func symbols(firstWeekday: Int, language: ResolvedLanguage = .zhHans) -> [String] {
        let base: [String]
        switch self {
        case .zhouChinese:
            if language == .zhHans {
                base = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]
            } else if language == .zhHant {
                base = ["週日", "週一", "週二", "週三", "週四", "週五", "週六"]
            } else {
                var cal = Calendar(identifier: .gregorian)
                cal.locale = language.locale
                let syms = cal.shortWeekdaySymbols
                base = syms.count == 7
                    ? syms.map { $0.replacingOccurrences(of: ".", with: "") }
                    : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
            }
        case .shortChinese:
            if language.isChineseFamily {
                base = ["日", "一", "二", "三", "四", "五", "六"]
            } else {
                var cal = Calendar(identifier: .gregorian)
                cal.locale = language.locale
                let syms = cal.veryShortWeekdaySymbols
                base = syms.count == 7 ? syms : ["S", "M", "T", "W", "T", "F", "S"]
            }
        case .englishShort:
            base = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        }
        let startIndex = min(max(firstWeekday - 1, 0), 6)
        return Array(base[startIndex...]) + Array(base[..<startIndex])
    }
}

public enum MenuBarDisplayMode: String, CaseIterable, Sendable, Identifiable {
    case iconAndClock
    case iconOnly
    case clockOnly

    public var id: String { rawValue }

    public func label(in strings: L10nStrings) -> String {
        switch self {
        case .iconAndClock: return strings.modeIconAndClock
        case .iconOnly: return strings.modeIconOnly
        case .clockOnly: return strings.modeClockOnly
        }
    }
}

public enum MenuBarIconStyle: String, CaseIterable, Sendable, Identifiable {
    case calendarBoxDate
    case calendarHeaderDate
    case weekdayStackDate
    case minimalSymbol

    public var id: String { rawValue }

    public func label(in strings: L10nStrings) -> String {
        switch self {
        case .calendarBoxDate: return strings.iconStyleBox
        case .calendarHeaderDate: return strings.iconStyleHeader
        case .weekdayStackDate: return strings.iconStyleWeekday
        case .minimalSymbol: return strings.iconStyleMinimal
        }
    }
}

@MainActor
@Observable
public final class AppSettings {
    private let defaults: UserDefaults

    // MARK: - Tab 1: General
    public var appLanguage: AppLanguage {
        didSet { defaults.set(appLanguage.rawValue, forKey: "appLanguage") }
    }

    public var launchAtLogin: Bool {
        didSet {
            defaults.set(launchAtLogin, forKey: "launchAtLogin")
            applyLaunchAtLogin(launchAtLogin)
        }
    }

    public var globalHotKeyEnabled: Bool {
        didSet { defaults.set(globalHotKeyEnabled, forKey: "globalHotKeyEnabled") }
    }

    public var globalHotKeyCode: UInt32 {
        didSet { defaults.set(Int(globalHotKeyCode), forKey: "globalHotKeyCode") }
    }

    public var globalHotKeyModifiers: UInt32 {
        didSet { defaults.set(Int(globalHotKeyModifiers), forKey: "globalHotKeyModifiers") }
    }

    public var appearanceMode: AppearanceMode {
        didSet { defaults.set(appearanceMode.rawValue, forKey: "appearanceMode") }
    }

    public var windowTranslucent: Bool {
        didSet { defaults.set(windowTranslucent, forKey: "windowTranslucent") }
    }

    public var popoverMaterial: PopoverMaterialOption {
        didSet { defaults.set(popoverMaterial.rawValue, forKey: "popoverMaterial") }
    }

    public var showDesktopWidget: Bool {
        didSet { defaults.set(showDesktopWidget, forKey: "showDesktopWidget") }
    }

    public var desktopWidgetSize: TokiWidgetSize {
        didSet { defaults.set(desktopWidgetSize.rawValue, forKey: "desktopWidgetSize") }
    }

    public var desktopWidgetOriginX: Double? {
        didSet {
            if let desktopWidgetOriginX {
                defaults.set(desktopWidgetOriginX, forKey: "desktopWidgetOriginX")
            } else {
                defaults.removeObject(forKey: "desktopWidgetOriginX")
            }
        }
    }

    public var desktopWidgetOriginY: Double? {
        didSet {
            if let desktopWidgetOriginY {
                defaults.set(desktopWidgetOriginY, forKey: "desktopWidgetOriginY")
            } else {
                defaults.removeObject(forKey: "desktopWidgetOriginY")
            }
        }
    }

    // MARK: - Tab 2: Calendar
    public var firstWeekday: Int {
        didSet { defaults.set(firstWeekday, forKey: "firstWeekday") }
    }

    public var weekdaySymbolStyle: WeekdaySymbolStyle {
        didSet { defaults.set(weekdaySymbolStyle.rawValue, forKey: "weekdaySymbolStyle") }
    }

    public var showEventDots: Bool {
        didSet { defaults.set(showEventDots, forKey: "showEventDots") }
    }

    public var showGridWeekNumbers: Bool {
        didSet { defaults.set(showGridWeekNumbers, forKey: "showGridWeekNumbers") }
    }

    public var rememberLastMonth: Bool {
        didSet { defaults.set(rememberLastMonth, forKey: "rememberLastMonth") }
    }

    public var showLunar: Bool {
        didSet { defaults.set(showLunar, forKey: "showLunar") }
    }

    public var showHolidaysAndSolarTerms: Bool {
        didSet { defaults.set(showHolidaysAndSolarTerms, forKey: "showHolidaysAndSolarTerms") }
    }

    public var holidayRegion: HolidayRegion {
        didSet { defaults.set(holidayRegion.rawValue, forKey: "holidayRegion") }
    }

    // MARK: - Tab 3: Schedule
    public var showAgendaList: Bool {
        didSet { defaults.set(showAgendaList, forKey: "showAgendaList") }
    }

    public var agendaDaysCount: Int {
        didSet { defaults.set(agendaDaysCount, forKey: "agendaDaysCount") }
    }

    public var showAgendaWeekNumber: Bool {
        didSet { defaults.set(showAgendaWeekNumber, forKey: "showAgendaWeekNumber") }
    }

    public var includeReminders: Bool {
        didSet { defaults.set(includeReminders, forKey: "includeReminders") }
    }

    public var defaultCalendarID: String {
        didSet { defaults.set(defaultCalendarID, forKey: "defaultCalendarID") }
    }

    public var defaultEventDurationMinutes: Int {
        didSet { defaults.set(defaultEventDurationMinutes, forKey: "defaultEventDurationMinutes") }
    }

    public var hiddenCalendarIDs: Set<String> {
        didSet { defaults.set(Array(hiddenCalendarIDs), forKey: "hiddenCalendarIDs") }
    }

    // MARK: - Tab 4: Menu Bar & Clock
    public var menuBarDisplayMode: MenuBarDisplayMode {
        didSet { defaults.set(menuBarDisplayMode.rawValue, forKey: "menuBarDisplayMode") }
    }

    public var menuBarIconStyle: MenuBarIconStyle {
        didSet { defaults.set(menuBarIconStyle.rawValue, forKey: "menuBarIconStyle") }
    }

    public var useCustomMenuBarFormat: Bool {
        didSet { defaults.set(useCustomMenuBarFormat, forKey: "useCustomMenuBarFormat") }
    }

    public var customMenuBarFormat: String {
        didSet { defaults.set(customMenuBarFormat, forKey: "customMenuBarFormat") }
    }

    public var menuBarShowWeekday: Bool {
        didSet { defaults.set(menuBarShowWeekday, forKey: "menuBarShowWeekday") }
    }

    public var menuBarShowDate: Bool {
        didSet { defaults.set(menuBarShowDate, forKey: "menuBarShowDate") }
    }

    public var menuBarUse24Hour: Bool {
        didSet { defaults.set(menuBarUse24Hour, forKey: "menuBarUse24Hour") }
    }

    public var menuBarShowAMPM: Bool {
        didSet { defaults.set(menuBarShowAMPM, forKey: "menuBarShowAMPM") }
    }

    public var menuBarShowSeconds: Bool {
        didSet { defaults.set(menuBarShowSeconds, forKey: "menuBarShowSeconds") }
    }

    public var menuBarShowNextEvent: Bool {
        didSet { defaults.set(menuBarShowNextEvent, forKey: "menuBarShowNextEvent") }
    }

    public var showPanelHeaderClock: Bool {
        didSet { defaults.set(showPanelHeaderClock, forKey: "showPanelHeaderClock") }
    }

    public var secondaryTimeZoneID: String {
        didSet { defaults.set(secondaryTimeZoneID, forKey: "secondaryTimeZoneID") }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        func boolVal(_ key: String, fallback: Bool) -> Bool {
            defaults.object(forKey: key) == nil ? fallback : defaults.bool(forKey: key)
        }
        func intVal(_ key: String, fallback: Int) -> Int {
            defaults.object(forKey: key) == nil ? fallback : defaults.integer(forKey: key)
        }

        self.appLanguage = AppLanguage(rawValue: defaults.string(forKey: "appLanguage") ?? "") ?? .system

        let smEnabled = (SMAppService.mainApp.status == .enabled)
        self.launchAtLogin = defaults.object(forKey: "launchAtLogin") == nil ? smEnabled : defaults.bool(forKey: "launchAtLogin")
        self.globalHotKeyEnabled = boolVal("globalHotKeyEnabled", fallback: true)
        self.globalHotKeyCode = UInt32(intVal("globalHotKeyCode", fallback: Int(kVK_ANSI_C)))
        self.globalHotKeyModifiers = UInt32(intVal("globalHotKeyModifiers", fallback: Int(cmdKey | optionKey)))
        self.appearanceMode = AppearanceMode(rawValue: defaults.string(forKey: "appearanceMode") ?? "") ?? .system
        self.windowTranslucent = boolVal("windowTranslucent", fallback: true)
        self.popoverMaterial = PopoverMaterialOption(rawValue: defaults.string(forKey: "popoverMaterial") ?? "") ?? .ultraThin
        self.showDesktopWidget = boolVal("showDesktopWidget", fallback: false)
        self.desktopWidgetSize = TokiWidgetSize(rawValue: defaults.string(forKey: "desktopWidgetSize") ?? "") ?? .medium
        self.desktopWidgetOriginX = defaults.object(forKey: "desktopWidgetOriginX") == nil ? nil : defaults.double(forKey: "desktopWidgetOriginX")
        self.desktopWidgetOriginY = defaults.object(forKey: "desktopWidgetOriginY") == nil ? nil : defaults.double(forKey: "desktopWidgetOriginY")

        self.firstWeekday = intVal("firstWeekday", fallback: 1)
        self.weekdaySymbolStyle = WeekdaySymbolStyle(rawValue: defaults.string(forKey: "weekdaySymbolStyle") ?? "") ?? .zhouChinese
        self.showEventDots = boolVal("showEventDots", fallback: true)
        self.showGridWeekNumbers = boolVal("showGridWeekNumbers", fallback: false)
        self.rememberLastMonth = boolVal("rememberLastMonth", fallback: false)
        self.showLunar = boolVal("showLunar", fallback: true)
        self.showHolidaysAndSolarTerms = boolVal("showHolidaysAndSolarTerms", fallback: true)
        self.holidayRegion = HolidayRegion(rawValue: defaults.string(forKey: "holidayRegion") ?? "") ?? .system

        self.showAgendaList = boolVal("showAgendaList", fallback: true)
        self.agendaDaysCount = intVal("agendaDaysCount", fallback: 7)
        self.showAgendaWeekNumber = boolVal("showAgendaWeekNumber", fallback: true)
        self.includeReminders = boolVal("includeReminders", fallback: true)
        self.defaultCalendarID = defaults.string(forKey: "defaultCalendarID") ?? ""
        self.defaultEventDurationMinutes = intVal("defaultEventDurationMinutes", fallback: 60)
        self.hiddenCalendarIDs = Set(defaults.stringArray(forKey: "hiddenCalendarIDs") ?? [])

        self.menuBarDisplayMode = MenuBarDisplayMode(rawValue: defaults.string(forKey: "menuBarDisplayMode") ?? "") ?? .iconAndClock
        self.menuBarIconStyle = MenuBarIconStyle(rawValue: defaults.string(forKey: "menuBarIconStyle") ?? "") ?? .calendarBoxDate
        self.useCustomMenuBarFormat = boolVal("useCustomMenuBarFormat", fallback: false)
        self.customMenuBarFormat = defaults.string(forKey: "customMenuBarFormat") ?? "EEE MMM d HH:mm"
        self.menuBarShowWeekday = boolVal("menuBarShowWeekday", fallback: true)
        self.menuBarShowDate = boolVal("menuBarShowDate", fallback: true)
        self.menuBarUse24Hour = boolVal("menuBarUse24Hour", fallback: true)
        self.menuBarShowAMPM = boolVal("menuBarShowAMPM", fallback: false)
        self.menuBarShowSeconds = boolVal("menuBarShowSeconds", fallback: false)
        self.menuBarShowNextEvent = boolVal("menuBarShowNextEvent", fallback: true)
        self.showPanelHeaderClock = boolVal("showPanelHeaderClock", fallback: true)
        self.secondaryTimeZoneID = defaults.string(forKey: "secondaryTimeZoneID") ?? ""
    }

    public var resolvedLanguage: ResolvedLanguage {
        appLanguage.resolved
    }

    public var resolvedHolidayRegion: HolidayRegion {
        holidayRegion.resolved(for: appLanguage)
    }

    public var strings: L10nStrings {
        L10n.strings(for: resolvedLanguage)
    }

    public var clockConfig: MenuBarClockConfig {
        MenuBarClockConfig(
            useCustomFormat: useCustomMenuBarFormat,
            customFormat: customMenuBarFormat,
            showDate: menuBarShowDate,
            showWeekday: menuBarShowWeekday,
            use24Hour: menuBarUse24Hour,
            showAMPM: menuBarShowAMPM,
            showSeconds: menuBarShowSeconds,
            showNextEvent: menuBarShowNextEvent,
            localeIdentifier: resolvedLanguage.localeIdentifier
        )
    }

    public var globalHotKeyDisplayString: String {
        var out = ""
        if (globalHotKeyModifiers & UInt32(controlKey)) != 0 { out += "⌃" }
        if (globalHotKeyModifiers & UInt32(optionKey)) != 0 { out += "⌥" }
        if (globalHotKeyModifiers & UInt32(shiftKey)) != 0 { out += "⇧" }
        if (globalHotKeyModifiers & UInt32(cmdKey)) != 0 { out += "⌘" }
        out += Self.keyCodeName(globalHotKeyCode)
        return out
    }

    private func applyLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            // Ad-hoc unsigned or unbundled debug runs can fail registration harmlessly
        }
    }

    public static func keyCodeName(_ code: UInt32) -> String {
        switch Int(code) {
        case kVK_ANSI_A: return "A"
        case kVK_ANSI_B: return "B"
        case kVK_ANSI_C: return "C"
        case kVK_ANSI_D: return "D"
        case kVK_ANSI_E: return "E"
        case kVK_ANSI_F: return "F"
        case kVK_ANSI_G: return "G"
        case kVK_ANSI_H: return "H"
        case kVK_ANSI_I: return "I"
        case kVK_ANSI_J: return "J"
        case kVK_ANSI_K: return "K"
        case kVK_ANSI_L: return "L"
        case kVK_ANSI_M: return "M"
        case kVK_ANSI_N: return "N"
        case kVK_ANSI_O: return "O"
        case kVK_ANSI_P: return "P"
        case kVK_ANSI_Q: return "Q"
        case kVK_ANSI_R: return "R"
        case kVK_ANSI_S: return "S"
        case kVK_ANSI_T: return "T"
        case kVK_ANSI_U: return "U"
        case kVK_ANSI_V: return "V"
        case kVK_ANSI_W: return "W"
        case kVK_ANSI_X: return "X"
        case kVK_ANSI_Y: return "Y"
        case kVK_ANSI_Z: return "Z"
        case kVK_ANSI_0: return "0"
        case kVK_ANSI_1: return "1"
        case kVK_ANSI_2: return "2"
        case kVK_ANSI_3: return "3"
        case kVK_ANSI_4: return "4"
        case kVK_ANSI_5: return "5"
        case kVK_ANSI_6: return "6"
        case kVK_ANSI_7: return "7"
        case kVK_ANSI_8: return "8"
        case kVK_ANSI_9: return "9"
        case kVK_Space: return "Space"
        case kVK_ANSI_Slash: return "/"
        case kVK_ANSI_Period: return "."
        case kVK_ANSI_Comma: return ","
        case kVK_ANSI_Semicolon: return ";"
        default: return "Key\(code)"
        }
    }
}

public struct WidgetPreferencesSnapshot: Sendable, Equatable {
    public static let hostSuiteName = "com.yun.toki"

    public let language: ResolvedLanguage
    public let firstWeekday: Int
    public let showLunar: Bool
    public let showHolidaysAndSolarTerms: Bool
    public let holidayRegion: HolidayRegion
    public let showEventDots: Bool
    public let use24Hour: Bool
    public let hiddenCalendarIDs: Set<String>

    public static func load(
        from primary: UserDefaults? = UserDefaults(suiteName: hostSuiteName),
        fallback: UserDefaults = .standard
    ) -> WidgetPreferencesSnapshot {
        func rawObject(_ key: String) -> Any? {
            primary?.object(forKey: key) ?? fallback.object(forKey: key)
        }
        func boolVal(_ key: String, defaultValue: Bool) -> Bool {
            if let num = rawObject(key) as? NSNumber { return num.boolValue }
            return defaultValue
        }
        func intVal(_ key: String, defaultValue: Int) -> Int {
            if let num = rawObject(key) as? NSNumber { return num.intValue }
            return defaultValue
        }

        let rawLang = (rawObject("appLanguage") as? String) ?? ""
        let appLang = AppLanguage(rawValue: rawLang) ?? .system
        let lang = appLang.resolved
        let rawRegion = (rawObject("holidayRegion") as? String) ?? ""
        let holidayRegion = (HolidayRegion(rawValue: rawRegion) ?? .system).resolved(for: appLang)
        let hidden = Set((rawObject("hiddenCalendarIDs") as? [String]) ?? [])

        return WidgetPreferencesSnapshot(
            language: lang,
            firstWeekday: intVal("firstWeekday", defaultValue: 1),
            showLunar: boolVal("showLunar", defaultValue: true),
            showHolidaysAndSolarTerms: boolVal("showHolidaysAndSolarTerms", defaultValue: true),
            holidayRegion: holidayRegion,
            showEventDots: boolVal("showEventDots", defaultValue: true),
            use24Hour: boolVal("menuBarUse24Hour", defaultValue: true),
            hiddenCalendarIDs: hidden
        )
    }
}
