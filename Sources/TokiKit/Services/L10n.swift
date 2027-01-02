import Foundation

public enum AppLanguage: String, CaseIterable, Sendable, Identifiable, Codable {
    case system = "system"
    case en = "en"
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"
    case ja = "ja"
    case ko = "ko"
    case de = "de"
    case fr = "fr"
    case es = "es"
    case pl = "pl"
    case ptBR = "pt-BR"
    case uk = "uk"
    case ru = "ru"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .system:
            return L10n.strings(for: ResolvedLanguage.fromSystem()).followSystemLanguage
        case .en: return "English"
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .ja: return "日本語"
        case .ko: return "한국어"
        case .de: return "Deutsch"
        case .fr: return "Français"
        case .es: return "Español"
        case .pl: return "Polski"
        case .ptBR: return "Português (Brasil)"
        case .uk: return "Українська"
        case .ru: return "Русский"
        }
    }

    public var resolved: ResolvedLanguage {
        switch self {
        case .system: return ResolvedLanguage.fromSystem()
        case .en: return .en
        case .zhHans: return .zhHans
        case .zhHant: return .zhHant
        case .ja: return .ja
        case .ko: return .ko
        case .de: return .de
        case .fr: return .fr
        case .es: return .es
        case .pl: return .pl
        case .ptBR: return .ptBR
        case .uk: return .uk
        case .ru: return .ru
        }
    }
}

public enum ResolvedLanguage: String, CaseIterable, Sendable, Equatable {
    case en = "en"
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"
    case ja = "ja"
    case ko = "ko"
    case de = "de"
    case fr = "fr"
    case es = "es"
    case pl = "pl"
    case ptBR = "pt-BR"
    case uk = "uk"
    case ru = "ru"

    public static func fromSystem(preferredLanguages: [String] = Locale.preferredLanguages) -> ResolvedLanguage {
        for raw in preferredLanguages {
            let lower = raw.lowercased()
            if lower.hasPrefix("zh-hant") || lower.hasPrefix("zh-tw") || lower.hasPrefix("zh-hk") || lower.hasPrefix("zh-mo") {
                return .zhHant
            }
            if lower.hasPrefix("zh") {
                return .zhHans
            }
            if lower.hasPrefix("ja") { return .ja }
            if lower.hasPrefix("ko") { return .ko }
            if lower.hasPrefix("de") { return .de }
            if lower.hasPrefix("fr") { return .fr }
            if lower.hasPrefix("es") { return .es }
            if lower.hasPrefix("pl") { return .pl }
            if lower.hasPrefix("pt") { return .ptBR }
            if lower.hasPrefix("uk") { return .uk }
            if lower.hasPrefix("ru") { return .ru }
            if lower.hasPrefix("en") { return .en }
        }
        return .en
    }

    public var localeIdentifier: String {
        switch self {
        case .en: return "en_US"
        case .zhHans: return "zh_CN"
        case .zhHant: return "zh_TW"
        case .ja: return "ja_JP"
        case .ko: return "ko_KR"
        case .de: return "de_DE"
        case .fr: return "fr_FR"
        case .es: return "es_ES"
        case .pl: return "pl_PL"
        case .ptBR: return "pt_BR"
        case .uk: return "uk_UA"
        case .ru: return "ru_RU"
        }
    }

    public var locale: Locale {
        Locale(identifier: localeIdentifier)
    }

    public var isChineseFamily: Bool {
        self == .zhHans || self == .zhHant
    }
}

public struct L10nStrings: Sendable {
    // Language & Common
    public let followSystemLanguage: String
    public let languageLabel: String
    public let todayShort: String
    public let backToToday: String
    public let join: String
    public let create: String
    public let saveChanges: String
    public let cancel: String
    public let done: String
    public let edit: String
    public let delete: String
    public let ongoing: String
    public let allDay: String
    public let reminderShort: String
    public let untitledEvent: String
    public let untitledReminder: String
    public let weekColumnHeader: String
    public let offDayBadge: String
    public let workDayBadge: String

    // Popover & Menus
    public let jumpYearMonthTooltip: String
    public let pinnedTooltip: String
    public let previousMonthTooltip: String
    public let nextMonthTooltip: String
    public let quickCreateTooltip: String
    public let openFullEditorTooltip: String
    public let newEventWindowMenu: String
    public let collapseQuickEntryMenu: String
    public let expandQuickEntryMenu: String
    public let hideAgendaListMenu: String
    public let showAgendaListMenu: String
    public let unpinFromDesktopMenu: String
    public let pinToDesktopMenu: String
    public let preferencesMenu: String
    public let quitTokiMenu: String
    public let openCalendarPanelMenu: String
    public let closeCalendarPanelMenu: String
    public let createEventOnDayMenu: String
    public let jumpButton: String
    public let quickEntryPlaceholder: String
    public let tokenTitle: String
    public let tokenDate: String
    public let tokenTime: String
    public let tokenDuration: String
    public let tokenCalendar: String
    public let openSettingsButton: String
    public let authorizeCalendarBanner: String
    public let authorizeButton: String
    public let openPrivacySettingsButton: String

    // Detail Popover & Editor
    public let quickAlertMenu: String
    public let alertNone: String
    public let alertAtTime: String
    public let alert5m: String
    public let alert15m: String
    public let alert30m: String
    public let alert1h: String
    public let alert1d: String
    public let copySummaryMenu: String
    public let recurringDeletePrompt: String
    public let deleteThisOnly: String
    public let deleteAllFuture: String
    public let newEventWindowTitle: String
    public let editEventWindowTitle: String
    public let eventSegment: String
    public let reminderSegment: String
    public let smartFillPlaceholder: String
    public let eventTitlePlaceholder: String
    public let reminderTitlePlaceholder: String
    public let locationOrLinkPlaceholder: String
    public let startTimeLabel: String
    public let dueTimeLabel: String
    public let endTimeLabel: String
    public let urlPlaceholder: String
    public let eventKitSyncHint: String

    // Settings Tabs & Controls
    public let settingsWindowTitle: String
    public let tabGeneral: String
    public let tabCalendar: String
    public let tabSchedule: String
    public let tabMenuBar: String
    public let tabAbout: String

    public let groupApplication: String
    public let launchAtLogin: String
    public let groupShortcuts: String
    public let enableGlobalHotKey: String
    public let toggleTokiHotKey: String
    public let recordShortcutPrompt: String
    public let keyboardNavigationTitle: String
    public let keyboardNavigationDesc: String
    public let groupAppearance: String
    public let themeMode: String
    public let themeLight: String
    public let themeDark: String
    public let themeSystem: String
    public let windowTranslucent: String
    public let backgroundMaterial: String
    public let materialOpaque: String

    public let groupCalendarView: String
    public let weekStartsOn: String
    public let sunday: String
    public let monday: String
    public let saturday: String
    public let weekdaySymbolStyleLabel: String
    public let weekdayStyleShort: String
    public let weekdayStyleVeryShort: String
    public let weekdayStyleEnglish: String
    public let showEventDots: String
    public let showWeekNumbersColumn: String
    public let rememberLastMonth: String
    public let groupLunarAndHolidays: String
    public let holidayRegionLabel: String
    public let showLunarCalendar: String
    public let showSolarTermsAndHolidays: String
    public let statutoryDataLabel: String
    public let syncingButton: String
    public let syncOnlineButton: String
    public let syncInProgressMsg: String
    public let syncUpToDateMsg: String

    public let groupAgendaList: String
    public let showAgendaListToggle: String
    public let agendaDaysSpan: String
    public let showWeekInSectionHeader: String
    public let integrateRemindersToggle: String
    public let groupNewEventDefaults: String
    public let defaultCalendarLabel: String
    public let followSystemDefault: String
    public let defaultDurationLabel: String
    public let groupSystemSync: String
    public let calendarPermissionLabel: String
    public let reminderPermissionLabel: String
    public let subscribedCalendarsLabel: String
    public let manageButton: String
    public let permissionAuthorized: String
    public let permissionRequest: String
    public let permissionGoToSettings: String
    public let manageCalendarsSheetTitle: String
    public let noCalendarsFoundHint: String

    public let groupMenuBarDisplay: String
    public let menuBarModeLabel: String
    public let modeIconAndClock: String
    public let modeIconOnly: String
    public let modeClockOnly: String
    public let iconStyleLabel: String
    public let iconStyleBox: String
    public let iconStyleHeader: String
    public let iconStyleWeekday: String
    public let iconStyleMinimal: String
    public let showNextMeetingCountdown: String
    public let groupStatusBarClock: String
    public let enableCustomFormat: String
    public let customFormatPlaceholder: String
    public let presetsLabel: String
    public let presetStandard: String
    public let presetSeconds: String
    public let presetDualUTC: String
    public let presetNewYork: String
    public let showDateToggle: String
    public let showWeekdayToggle: String
    public let use24HourToggle: String
    public let showAMPMToggle: String
    public let showSecondsToggle: String
    public let groupPanelHeaderClock: String
    public let showPanelClockToggle: String
    public let secondaryTimeZoneLabel: String
    public let secondaryTimeZonePlaceholder: String

    public let aboutBuildSubtitle: String
    public let aboutPrivacyBullet: String
    public let aboutAlmanacBullet: String
    public let aboutMeetingBullet: String
    public let aboutURLSchemeBullet: String
    public let aboutCreditsBullet: String
    public let checkForUpdatesButton: String
    public let checkingForUpdatesButton: String
    public let upToDateStatus: String
    public let downloadUpdateButton: String
    public let repeatLabel: String
    public let endRepeatLabel: String
    public let openInMapsButton: String
    public let attendeesHeader: String
    public let unnamedParticipant: String
    public let organizerBadge: String
    public let youBadge: String
    public let groupDesktopWidget: String
    public let showDesktopWidgetToggle: String
    public let widgetSizeLabel: String
    public let widgetDescription: String

    // Errors
    public let errCalendarDenied: String
    public let errReminderDenied: String
    public let errNoWritableCalendar: String
    public let errItemNotFound: String
    public let errEmptyTitle: String
}

public enum L10n {
    public static func strings(for language: AppLanguage) -> L10nStrings {
        strings(for: language.resolved)
    }

    public static func strings(for resolved: ResolvedLanguage) -> L10nStrings {
        switch resolved {
        case .zhHans: return zhHans
        case .zhHant: return zhHant
        case .ja: return ja
        case .ko: return ko
        case .de: return de
        case .fr: return fr
        case .es: return es
        case .pl: return pl
        case .ptBR: return ptBR
        case .uk: return uk
        case .ru: return ru
        case .en: return en
        }
    }

    // MARK: - Dynamic Parameterized Formatters

    public static func formatMonthHeader(_ date: Date, language: ResolvedLanguage) -> String {
        formatWithCachedTemplate(template: "yMMMM", date: date, locale: language.locale)
    }

    public static func formatShortMonthDay(_ date: Date, language: ResolvedLanguage, timeZone: TimeZone = .current) -> String {
        formatWithCachedTemplate(template: "MMMd", date: date, locale: language.locale, timeZone: timeZone)
    }

    public static func formatClockWeekdayFull(_ date: Date, locale: Locale, timeZone: TimeZone = .current) -> String {
        formatWithCachedPattern(pattern: "EEEE", date: date, locale: locale, timeZone: timeZone)
    }

    public static func formatClockTime(
        _ date: Date,
        use24Hour: Bool,
        showAMPM: Bool,
        showSeconds: Bool,
        locale: Locale,
        timeZone: TimeZone = .current
    ) -> String {
        if use24Hour {
            let pattern = showSeconds ? "HH:mm:ss" : "HH:mm"
            return formatWithCachedPattern(pattern: pattern, date: date, locale: locale, timeZone: timeZone)
        }
        if showAMPM {
            let template = showSeconds ? "hmsa" : "hma"
            return formatWithCachedTemplate(template: template, date: date, locale: locale, timeZone: timeZone)
        } else {
            let pattern = showSeconds ? "h:mm:ss" : "h:mm"
            return formatWithCachedPattern(pattern: pattern, date: date, locale: locale, timeZone: timeZone)
        }
    }

    public static func formatAgendaSectionDate(_ date: Date, isoWeek: Int, showWeek: Bool, language: ResolvedLanguage) -> String {
        let base = formatWithCachedTemplate(template: "yMMMd", date: date, locale: language.locale)
        guard showWeek else { return base }
        let weekPart: String
        switch language {
        case .zhHans, .zhHant: weekPart = "第\(isoWeek)周"
        case .ja: weekPart = "第\(isoWeek)週"
        case .ko: weekPart = "\(isoWeek)주차"
        case .de: weekPart = "KW \(isoWeek)"
        case .fr: weekPart = "Sem. \(isoWeek)"
        case .es: weekPart = "Sem. \(isoWeek)"
        case .pl: weekPart = "Tydz. \(isoWeek)"
        case .ptBR: weekPart = "Sem. \(isoWeek)"
        case .uk: weekPart = "\(isoWeek)-й тиж."
        case .ru: weekPart = "\(isoWeek)-я нед."
        case .en: weekPart = "W\(isoWeek)"
        }
        return "\(base), \(weekPart)"
    }

    public static func formatEmptyAgenda(days: Int, language: ResolvedLanguage) -> String {
        switch language {
        case .zhHans: return "未来 \(days) 天暂无日程安排"
        case .zhHant: return "未來 \(days) 天暫無行程安排"
        case .ja: return "今後 \(days) 日間の予定はありません"
        case .ko: return "향후 \(days)일간 일정이 없습니다"
        case .de: return days == 1 ? "Keine Termine in den nächsten 24 Stunden" : "Keine Termine in den nächsten \(days) Tagen"
        case .fr: return days == 1 ? "Aucun événement aujourd’hui" : "Aucun événement dans les \(days) prochains jours"
        case .es: return days == 1 ? "Sin eventos para hoy" : "Sin eventos en los próximos \(days) días"
        case .pl: return days == 1 ? "Brak wydarzeń na dziś" : "Brak wydarzeń w ciągu najbliższych \(days) dni"
        case .ptBR: return days == 1 ? "Nenhum evento para hoje" : "Nenhum evento nos próximos \(days) dias"
        case .uk: return days == 1 ? "Немає подій на сьогодні" : "Немає подій на наступні \(days) дн."
        case .ru: return days == 1 ? "Нет событий на сегодня" : "Нет событий на ближайшие \(days) дн."
        case .en: return days == 1 ? "No upcoming events today" : "No upcoming events in the next \(days) days"
        }
    }

    public static func formatDaysOption(_ days: Int, language: ResolvedLanguage) -> String {
        switch language {
        case .zhHans, .zhHant: return "\(days) 天"
        case .ja: return "\(days) 日間"
        case .ko: return "\(days)일"
        case .de: return days == 1 ? "1 Tag" : "\(days) Tage"
        case .fr: return days == 1 ? "1 jour" : "\(days) jours"
        case .es: return days == 1 ? "1 día" : "\(days) días"
        case .pl: return days == 1 ? "1 dzień" : "\(days) dni"
        case .ptBR: return days == 1 ? "1 dia" : "\(days) dias"
        case .uk: return "\(days) дн."
        case .ru: return "\(days) дн."
        case .en: return days == 1 ? "1 day" : "\(days) days"
        }
    }

    public static func formatDuration(minutes: Int, language: ResolvedLanguage) -> String {
        if minutes <= 0 { return "" }
        if minutes < 60 {
            switch language {
            case .zhHans: return "\(minutes)分钟"
            case .zhHant: return "\(minutes)分鐘"
            case .ja: return "\(minutes)分"
            case .ko: return "\(minutes)분"
            case .de: return "\(minutes) Min."
            case .fr, .en: return "\(minutes)m"
            case .es, .pl, .ptBR: return "\(minutes) min"
            case .uk: return "\(minutes) хв"
            case .ru: return "\(minutes) мин"
            }
        }
        let h = minutes / 60
        let m = minutes % 60
        switch language {
        case .zhHans:
            if m == 0 { return "\(h)小时" }
            if m == 30 { return "\(h).5小时" }
            return "\(h)小时\(m)分"
        case .zhHant:
            if m == 0 { return "\(h)小時" }
            if m == 30 { return "\(h).5小時" }
            return "\(h)小時\(m)分"
        case .ja:
            return m == 0 ? "\(h)時間" : "\(h)時間\(m)分"
        case .ko:
            return m == 0 ? "\(h)시간" : "\(h)시간 \(m)분"
        case .uk:
            return m == 0 ? "\(h) год" : "\(h) год \(m) хв"
        case .ru:
            return m == 0 ? "\(h) ч" : "\(h) ч \(m) мин"
        default:
            return m == 0 ? "\(h)h" : "\(h)h \(m)m"
        }
    }

    public static func formatNextEventCountdown(title: String, minutes: Int, isOngoing: Bool, language: ResolvedLanguage) -> String {
        let dur = formatDuration(minutes: minutes, language: language)
        if isOngoing {
            switch language {
            case .zhHans, .zhHant: return "\(title) · 剩\(dur)"
            case .ja: return "\(title) · 残り\(dur)"
            case .ko: return "\(title) · \(dur) 남음"
            case .de: return "\(title) · noch \(dur)"
            case .fr: return "\(title) · reste \(dur)"
            case .es: return "\(title) · quedan \(dur)"
            case .pl: return "\(title) · pozostało \(dur)"
            case .ptBR: return "\(title) · faltam \(dur)"
            case .uk: return "\(title) · ще \(dur)"
            case .ru: return "\(title) · ост. \(dur)"
            case .en: return "\(title) · \(dur) left"
            }
        } else {
            switch language {
            case .zhHans, .zhHant: return "\(title) · \(dur)后"
            case .ja: return "\(title) · \(dur)後"
            case .ko: return "\(title) · \(dur) 후"
            case .de, .en: return "\(title) · in \(dur)"
            case .fr: return "\(title) · dans \(dur)"
            case .es, .ptBR: return "\(title) · en \(dur)"
            case .pl: return "\(title) · za \(dur)"
            case .uk, .ru: return "\(title) · через \(dur)"
            }
        }
    }

    public static func formatAlertBadge(minutes: Int, language: ResolvedLanguage) -> String {
        let s = strings(for: language)
        if minutes == 0 { return "· \(s.alertAtTime)" }
        let dur = formatDuration(minutes: minutes, language: language)
        switch language {
        case .zhHans: return "· 提前 \(dur)提醒"
        case .zhHant: return "· 提前 \(dur)提醒"
        case .ja: return "· \(dur)前に通知"
        case .ko: return "· \(dur) 전 알림"
        case .de: return "· \(dur) vorher"
        case .fr: return "· \(dur) avant"
        case .es, .ptBR: return "· \(dur) antes"
        case .pl: return "· \(dur) przed"
        case .uk: return "· за \(dur)"
        case .ru: return "· за \(dur)"
        case .en: return "· \(dur) before"
        }
    }

    public static func formatHolidaySyncInProgress(region rawRegion: HolidayRegion, language: ResolvedLanguage) -> String {
        let region = rawRegion.resolved
        if region == .cn {
            return strings(for: language).syncInProgressMsg
        }
        let country = holidayRegionName(region, language: language)
        switch language {
        case .zhHans: return "正在在线同步 \(country) 最新法定节假日数据…"
        case .zhHant: return "正在線上同步 \(country) 最新法定節假日資料…"
        case .ja: return "\(country) の最新祝日データを同期中…"
        case .ko: return "\(country) 최신 공휴일 데이터를 동기화하는 중…"
        case .de: return "Aktualisiere Feiertagsdaten für \(country)…"
        case .fr: return "Synchronisation des jours fériés (\(country))…"
        case .es: return "Sincronizando festivos de \(country)…"
        case .pl: return "Synchronizacja dni wolnych (\(country))…"
        case .ptBR: return "Sincronizando feriados (\(country))…"
        case .uk: return "Оновлення даних свят (\(country))…"
        case .ru: return "Синхронизация данных праздников (\(country))…"
        case .en: return "Syncing latest public holidays for \(country)…"
        }
    }

    public static func formatHolidaySyncSuccess(years: [Int], language: ResolvedLanguage) -> String {
        let list = years.map(String.init).joined(separator: ", ")
        switch language {
        case .zhHans: return "已成功更新 \(list) 年法定节假日数据。"
        case .zhHant: return "已成功更新 \(list) 年法定節假日資料。"
        case .ja: return "\(list) 年の休日データを更新しました。"
        case .ko: return "\(list)년 공휴일 데이터를 업데이트했습니다."
        case .de: return "Feiertagsdaten für \(list) erfolgreich aktualisiert."
        case .fr: return "Jours fériés mis à jour pour \(list)."
        case .es: return "Festivos actualizados para \(list)."
        case .pl: return "Zaktualizowano dane o dniach wolnych dla: \(list)."
        case .ptBR: return "Feriados atualizados para \(list)."
        case .uk: return "Оновлено дані свят за \(list)."
        case .ru: return "Обновлены данные выходных за \(list)."
        case .en: return "Updated holiday data for \(list)."
        }
    }

    public static func formatHolidaySyncUpToDate(region rawRegion: HolidayRegion, language: ResolvedLanguage) -> String {
        let region = rawRegion.resolved
        if region == .cn {
            return strings(for: language).syncUpToDateMsg
        }
        let span = region.bundledYearRangeDescription
        switch language {
        case .zhHans: return "当前已是最新数据（内置 \(span)）。"
        case .zhHant: return "目前已是最新資料（內建 \(span)）。"
        case .ja: return "最新データです（\(span) 同梱）。"
        case .ko: return "최신 데이터입니다 (\(span) 내장)."
        case .de: return "Feiertagsdaten sind aktuell (\(span) integriert)."
        case .fr: return "Les données sont à jour (\(span) inclus)."
        case .es: return "Datos actualizados (\(span) incluidos)."
        case .pl: return "Dane są aktualne (\(span) wbudowane)."
        case .ptBR: return "Dados atualizados (\(span) incluídos)."
        case .uk: return "Дані актуальні (\(span) вбудовано)."
        case .ru: return "Данные актуальны (\(span) встроено)."
        case .en: return "Holiday schedule is up to date (\(span) bundled)."
        }
    }

    public static func formatHolidaySyncFailure(
        error: String,
        region rawRegion: HolidayRegion = .cn,
        language: ResolvedLanguage
    ) -> String {
        let span = rawRegion.resolved.bundledYearRangeDescription.isEmpty ? "2015–2027" : rawRegion.resolved.bundledYearRangeDescription
        switch language {
        case .zhHans: return "同步失败（离线内置 \(span) 数据仍正常生效）：\(error)"
        case .zhHant: return "同步失敗（離線內建 \(span) 資料仍正常生效）：\(error)"
        case .ja: return "同期失敗（内蔵 \(span) データは引き続き有効）：\(error)"
        case .ko: return "동기화 실패 (내장된 \(span) 데이터는 계속 작동): \(error)"
        case .de: return "Sync fehlgeschlagen (integrierte Daten \(span) bleiben aktiv): \(error)"
        case .fr: return "Échec de synchronisation (données \(span) intégrées actives) : \(error)"
        case .es: return "Error al sincronizar (datos \(span) integrados siguen activos): \(error)"
        case .pl: return "Błąd synchronizacji (wbudowane dane \(span) pozostają aktywne): \(error)"
        case .ptBR: return "Falha ao sincronizar (dados \(span) incluídos seguem ativos): \(error)"
        case .uk: return "Помилка оновлення (вбудовані дані \(span) залишаються активними): \(error)"
        case .ru: return "Ошибка обновления (встроенные данные \(span) остаются активными): \(error)"
        case .en: return "Sync failed (bundled \(span) offline data remains active): \(error)"
        }
    }

    public static func formatUpdateAvailable(version: String, language: ResolvedLanguage) -> String {
        switch language {
        case .zhHans: return "发现新版本 v\(version)"
        case .zhHant: return "發現新版本 v\(version)"
        case .ja: return "新しいバージョン v\(version) が利用可能です"
        case .ko: return "새 버전 v\(version) 사용 가능"
        case .de: return "Neue Version v\(version) verfügbar"
        case .fr: return "Nouvelle version v\(version) disponible"
        case .es: return "Nueva versión v\(version) disponible"
        case .pl: return "Dostępna nowa wersja v\(version)"
        case .ptBR: return "Nova versão v\(version) disponível"
        case .uk: return "Доступна нова версія v\(version)"
        case .ru: return "Доступна новая версия v\(version)"
        case .en: return "New version v\(version) available"
        }
    }

    public static func formatUpdateCheckFailed(error: String, language: ResolvedLanguage) -> String {
        switch language {
        case .zhHans: return "检查更新失败：\(error)"
        case .zhHant: return "檢查更新失敗：\(error)"
        case .ja: return "アップデートの確認に失敗しました：\(error)"
        case .ko: return "업데이트 확인 실패: \(error)"
        case .de: return "Update-Prüfung fehlgeschlagen: \(error)"
        case .fr: return "Échec de la vérification : \(error)"
        case .es: return "Error al buscar actualizaciones: \(error)"
        case .pl: return "Nie udało się sprawdzić aktualizacji: \(error)"
        case .ptBR: return "Falha ao verificar atualizações: \(error)"
        case .uk: return "Не вдалося перевірити оновлення: \(error)"
        case .ru: return "Не удалось проверить обновления: \(error)"
        case .en: return "Update check failed: \(error)"
        }
    }

    public static func recurrenceLabel(_ option: EventRecurrenceRuleOption, language: ResolvedLanguage) -> String {
        switch (option, language) {
        case (.none, .zhHans): return "不重复"
        case (.daily, .zhHans): return "每天"
        case (.weekdays, .zhHans): return "每个工作日"
        case (.weekly, .zhHans): return "每周"
        case (.biweekly, .zhHans): return "每两周"
        case (.monthly, .zhHans): return "每月"
        case (.yearly, .zhHans): return "每年"
        case (.customPreserved, .zhHans): return "自定义规则"

        case (.none, .zhHant): return "不重複"
        case (.daily, .zhHant): return "每天"
        case (.weekdays, .zhHant): return "每個工作日"
        case (.weekly, .zhHant): return "每週"
        case (.biweekly, .zhHant): return "每兩週"
        case (.monthly, .zhHant): return "每月"
        case (.yearly, .zhHant): return "每年"
        case (.customPreserved, .zhHant): return "自訂規則"

        case (.none, .ja): return "なし"
        case (.daily, .ja): return "毎日"
        case (.weekdays, .ja): return "平日 (月〜金)"
        case (.weekly, .ja): return "毎週"
        case (.biweekly, .ja): return "隔週"
        case (.monthly, .ja): return "毎月"
        case (.yearly, .ja): return "毎年"
        case (.customPreserved, .ja): return "カスタム"

        case (.none, .ko): return "안 함"
        case (.daily, .ko): return "매일"
        case (.weekdays, .ko): return "평일 (월~금)"
        case (.weekly, .ko): return "매주"
        case (.biweekly, .ko): return "격주"
        case (.monthly, .ko): return "매월"
        case (.yearly, .ko): return "매년"
        case (.customPreserved, .ko): return "사용자 지정"

        case (.none, .de): return "Nie"
        case (.daily, .de): return "Täglich"
        case (.weekdays, .de): return "Werktags (Mo–Fr)"
        case (.weekly, .de): return "Wöchentlich"
        case (.biweekly, .de): return "Alle 2 Wochen"
        case (.monthly, .de): return "Monatlich"
        case (.yearly, .de): return "Jährlich"
        case (.customPreserved, .de): return "Eigene Regel"

        case (.none, .fr): return "Jamais"
        case (.daily, .fr): return "Tous les jours"
        case (.weekdays, .fr): return "Jours ouvrés"
        case (.weekly, .fr): return "Toutes les semaines"
        case (.biweekly, .fr): return "Toutes les 2 semaines"
        case (.monthly, .fr): return "Tous les mois"
        case (.yearly, .fr): return "Tous les ans"
        case (.customPreserved, .fr): return "Personnalisée"

        case (.none, .es): return "Nunca"
        case (.daily, .es): return "Cada día"
        case (.weekdays, .es): return "Días laborables"
        case (.weekly, .es): return "Cada semana"
        case (.biweekly, .es): return "Cada 2 semanas"
        case (.monthly, .es): return "Cada mes"
        case (.yearly, .es): return "Cada año"
        case (.customPreserved, .es): return "Personalizada"

        case (.none, .pl): return "Nigdy"
        case (.daily, .pl): return "Codziennie"
        case (.weekdays, .pl): return "Dni robocze"
        case (.weekly, .pl): return "Co tydzień"
        case (.biweekly, .pl): return "Co 2 tygodnie"
        case (.monthly, .pl): return "Co miesiąc"
        case (.yearly, .pl): return "Co rok"
        case (.customPreserved, .pl): return "Własna"

        case (.none, .ptBR): return "Nunca"
        case (.daily, .ptBR): return "Todos os dias"
        case (.weekdays, .ptBR): return "Dias úteis"
        case (.weekly, .ptBR): return "Toda semana"
        case (.biweekly, .ptBR): return "A cada 2 semanas"
        case (.monthly, .ptBR): return "Todo mês"
        case (.yearly, .ptBR): return "Todo ano"
        case (.customPreserved, .ptBR): return "Personalizada"

        case (.none, .uk): return "Ніколи"
        case (.daily, .uk): return "Щодня"
        case (.weekdays, .uk): return "Будні (Пн–Пт)"
        case (.weekly, .uk): return "Щотижня"
        case (.biweekly, .uk): return "Кожні 2 тижні"
        case (.monthly, .uk): return "Щомісяця"
        case (.yearly, .uk): return "Щороку"
        case (.customPreserved, .uk): return "Власне правило"

        case (.none, .ru): return "Никогда"
        case (.daily, .ru): return "Каждый день"
        case (.weekdays, .ru): return "По будням"
        case (.weekly, .ru): return "Каждую неделю"
        case (.biweekly, .ru): return "Каждые 2 недели"
        case (.monthly, .ru): return "Каждый месяц"
        case (.yearly, .ru): return "Каждый год"
        case (.customPreserved, .ru): return "Особое правило"

        case (.none, .en): return "Never"
        case (.daily, .en): return "Every Day"
        case (.weekdays, .en): return "Every Weekday"
        case (.weekly, .en): return "Every Week"
        case (.biweekly, .en): return "Every 2 Weeks"
        case (.monthly, .en): return "Every Month"
        case (.yearly, .en): return "Every Year"
        case (.customPreserved, .en): return "Custom"
        }
    }

    public static func attendeeStatusLabel(_ status: AttendeeResponseStatus, language: ResolvedLanguage) -> String {
        switch (status, language) {
        case (.accepted, .zhHans): return "已接受"
        case (.tentative, .zhHans): return "可能参加"
        case (.declined, .zhHans): return "已拒绝"
        case (.pending, .zhHans): return "待回复"

        case (.accepted, .zhHant): return "已接受"
        case (.tentative, .zhHant): return "可能參加"
        case (.declined, .zhHant): return "已拒絕"
        case (.pending, .zhHant): return "待回覆"

        case (.accepted, .ja): return "承諾"
        case (.tentative, .ja): return "仮承諾"
        case (.declined, .ja): return "辞退"
        case (.pending, .ja): return "未回答"

        case (.accepted, .ko): return "수락함"
        case (.tentative, .ko): return "미정"
        case (.declined, .ko): return "거절함"
        case (.pending, .ko): return "대기 중"

        case (.accepted, .de): return "Zugesagt"
        case (.tentative, .de): return "Vielleicht"
        case (.declined, .de): return "Abgesagt"
        case (.pending, .de): return "Ausstehend"

        case (.accepted, .fr): return "Accepté"
        case (.tentative, .fr): return "Peut-être"
        case (.declined, .fr): return "Refusé"
        case (.pending, .fr): return "En attente"

        case (.accepted, .es): return "Aceptado"
        case (.tentative, .es): return "Quizás"
        case (.declined, .es): return "Rechazado"
        case (.pending, .es): return "Pendiente"

        case (.accepted, .pl): return "Zaakceptowano"
        case (.tentative, .pl): return "Może"
        case (.declined, .pl): return "Odrzucono"
        case (.pending, .pl): return "Oczekuje"

        case (.accepted, .ptBR): return "Aceito"
        case (.tentative, .ptBR): return "Talvez"
        case (.declined, .ptBR): return "Recusado"
        case (.pending, .ptBR): return "Pendente"

        case (.accepted, .uk): return "Прийнято"
        case (.tentative, .uk): return "Можливо"
        case (.declined, .uk): return "Відхилено"
        case (.pending, .uk): return "Очікується"

        case (.accepted, .ru): return "Принято"
        case (.tentative, .ru): return "Возможно"
        case (.declined, .ru): return "Отклонено"
        case (.pending, .ru): return "Ожидание"

        case (.accepted, .en): return "Accepted"
        case (.tentative, .en): return "Tentative"
        case (.declined, .en): return "Declined"
        case (.pending, .en): return "Pending"
        }
    }

    public static func widgetSizeName(_ size: TokiWidgetSize, language: ResolvedLanguage) -> String {
        switch (size, language) {
        case (.small, .zhHans): return "小号"
        case (.medium, .zhHans): return "中号"
        case (.large, .zhHans): return "大号"
        case (.small, .zhHant): return "小"
        case (.medium, .zhHant): return "中"
        case (.large, .zhHant): return "大"
        case (.small, .ja): return "小"
        case (.medium, .ja): return "中"
        case (.large, .ja): return "大"
        case (.small, .ko): return "소형"
        case (.medium, .ko): return "중형"
        case (.large, .ko): return "대형"
        case (.small, .de): return "Klein"
        case (.medium, .de): return "Mittel"
        case (.large, .de): return "Groß"
        case (.small, .fr): return "Petit"
        case (.medium, .fr): return "Moyen"
        case (.large, .fr): return "Grand"
        case (.small, .es): return "Pequeño"
        case (.medium, .es): return "Mediano"
        case (.large, .es): return "Grande"
        case (.small, .pl): return "Mały"
        case (.medium, .pl): return "Średni"
        case (.large, .pl): return "Duży"
        case (.small, .ptBR): return "Pequeno"
        case (.medium, .ptBR): return "Médio"
        case (.large, .ptBR): return "Grande"
        case (.small, .uk): return "Малий"
        case (.medium, .uk): return "Середній"
        case (.large, .uk): return "Великий"
        case (.small, .ru): return "Малый"
        case (.medium, .ru): return "Средний"
        case (.large, .ru): return "Большой"
        case (.small, .en): return "Small"
        case (.medium, .en): return "Medium"
        case (.large, .en): return "Large"
        }
    }

    public static func localizedFixedHoliday(
        monthDay: String,
        language: ResolvedLanguage,
        region: HolidayRegion = .cn
    ) -> String? {
        let effectiveRegion = region.resolved
        switch monthDay {
        case "01-01":
            switch language {
            case .zhHans, .zhHant: return "元旦"
            case .ja: return "元日"
            case .ko: return "신정"
            case .de: return "Neujahr"
            case .fr: return "Jour de l’An"
            case .es: return "Año Nuevo"
            case .pl: return "Nowy Rok"
            case .ptBR: return "Ano Novo"
            case .uk: return "Новий рік"
            case .ru: return "Новый год"
            case .en: return "New Year"
            }
        case "02-14":
            switch language {
            case .zhHans: return "情人节"
            case .zhHant: return "情人節"
            case .ja: return "バレンタイン"
            case .ko: return "밸런타인"
            case .de: return "Valentinstag"
            case .fr: return "Saint-Valentin"
            case .es: return "San Valentín"
            case .pl: return "Walentynki"
            case .ptBR: return "Dia dos Namorados"
            case .uk: return "День Валентина"
            case .ru: return "День Валентина"
            case .en: return "Valentine’s"
            }
        case "03-08" where effectiveRegion == .cn:
            switch language {
            case .zhHans: return "妇女节"
            case .zhHant: return "婦女節"
            default: return nil
            }
        case "05-01" where effectiveRegion == .cn || effectiveRegion == .none:
            switch language {
            case .zhHans: return "劳动节"
            case .zhHant: return "勞動節"
            case .ja: return "メーデー"
            case .ko: return "근로자의 날"
            case .de: return "Tag der Arbeit"
            case .fr: return "Fête du Travail"
            case .es: return "Día del Trabajo"
            case .pl: return "Święto Pracy"
            case .ptBR: return "Dia do Trabalho"
            case .uk: return "День праці"
            case .ru: return "Праздник труда"
            case .en: return "May Day"
            }
        case "05-04" where effectiveRegion == .cn:
            switch language {
            case .zhHans: return "青年节"
            case .zhHant: return "青年節"
            default: return nil
            }
        case "06-01" where effectiveRegion == .cn:
            switch language {
            case .zhHans: return "儿童节"
            case .zhHant: return "兒童節"
            default: return nil
            }
        case "09-10" where effectiveRegion == .cn:
            switch language {
            case .zhHans: return "教师节"
            case .zhHant: return "教師節"
            default: return nil
            }
        case "10-01" where effectiveRegion == .cn:
            switch language {
            case .zhHans: return "国庆节"
            case .zhHant: return "國慶節"
            case .ja: return "国慶節"
            case .ko: return "국경절"
            case .de: return "Nationalfeiertag"
            case .fr: return "Fête nationale"
            case .es: return "Día Nacional"
            case .pl: return "Święto Narodowe"
            case .ptBR: return "Dia Nacional"
            case .uk: return "Нац. свято"
            case .ru: return "Нац. день"
            case .en: return "National Day"
            }
        case "10-31":
            switch language {
            case .zhHans: return "万圣夜"
            case .zhHant: return "萬聖夜"
            case .ja: return "ハロウィン"
            case .ko: return "할로윈"
            case .de, .fr, .es, .pl, .ptBR, .en: return "Halloween"
            case .uk: return "Геловін"
            case .ru: return "Хэллоуин"
            }
        case "12-24":
            switch language {
            case .zhHans, .zhHant: return "平安夜"
            case .ja: return "イブ"
            case .ko: return "크리스마스 이브"
            case .de: return "Heiligabend"
            case .fr: return "Réveillon"
            case .es: return "Nochebuena"
            case .pl: return "Wigilia"
            case .ptBR: return "Véspera Natal"
            case .uk: return "Святвечір"
            case .ru: return "Сочельник"
            case .en: return "Christmas Eve"
            }
        case "12-25":
            switch language {
            case .zhHans: return "圣诞节"
            case .zhHant: return "聖誕節"
            case .ja: return "クリスマス"
            case .ko: return "크리스마스"
            case .de: return "Weihnachten"
            case .fr: return "Noël"
            case .es: return "Navidad"
            case .pl: return "Boże Narodzenie"
            case .ptBR: return "Natal"
            case .uk: return "Різдво"
            case .ru: return "Рождество"
            case .en: return "Christmas"
            }
        default:
            return nil
        }
    }

    public static func localizedChineseTraditionalFestival(_ zhHansKey: String, language: ResolvedLanguage) -> String {
        if language == .zhHans { return zhHansKey }
        switch zhHansKey {
        case "除夕":
            switch language {
            case .zhHant, .ja: return "除夕"
            case .ko: return "섣달그믐"
            default: return "Lunar NY Eve"
            }
        case "春节":
            switch language {
            case .zhHant, .ja: return "春節"
            case .ko: return "설날"
            default: return "Spring Festival"
            }
        case "元宵节":
            return language == .zhHant ? "元宵節" : (language == .ja ? "元宵節" : "Lantern Fest")
        case "龙抬头":
            return (language == .zhHant || language == .ja) ? "龍抬頭" : "Dragon Head"
        case "清明节":
            switch language {
            case .zhHant, .ja: return "清明節"
            case .ko: return "청명절"
            default: return "Qingming"
            }
        case "端午节":
            switch language {
            case .zhHant, .ja: return "端午節"
            case .ko: return "단오"
            default: return "Dragon Boat"
            }
        case "七夕":
            return language.isChineseFamily || language == .ja ? "七夕" : "Qixi"
        case "中元节":
            return (language == .zhHant || language == .ja) ? "中元節" : "Ghost Fest"
        case "中秋节":
            switch language {
            case .zhHant: return "中秋節"
            case .ja: return "中秋の名月"
            case .ko: return "추석"
            default: return "Mid-Autumn"
            }
        case "重阳节":
            return (language == .zhHant || language == .ja) ? "重陽節" : "Double Ninth"
        case "腊八节":
            return (language == .zhHant || language == .ja) ? "臘八節" : "Laba Fest"
        default:
            return zhHansKey
        }
    }

    public static func compactGridHolidayTitle(_ raw: String) -> String {
        switch raw {
        case "Thanksgiving Day": return "Thanksgiving"
        case "Martin Luther King, Jr. Day": return "MLK Jr. Day"
        case "Juneteenth National Independence Day": return "Juneteenth"
        case "Christmas Day": return "Christmas"
        case "New Year's Day": return "New Year"
        case "Erster Weihnachtstag": return "1. Weihnacht"
        case "Zweiter Weihnachtstag": return "2. Weihnacht"
        case "Tag der Deutschen Einheit": return "Dt. Einheit"
        case "香港特別行政區成立紀念日": return "特區成立日"
        case "香港特别行政区成立纪念日": return "特区成立日"
        default:
            if raw.count > 12, raw.hasSuffix(" Day") {
                return String(raw.dropLast(4))
            }
            return raw
        }
    }

    public static func holidayRegionName(
        _ region: HolidayRegion,
        language: ResolvedLanguage,
        resolvedAutoRegion: HolidayRegion? = nil
    ) -> String {
        let s = strings(for: language)
        switch region {
        case .system:
            let autoPrefix: String
            switch language {
            case .fr: autoPrefix = "Automatique"
            case .es: autoPrefix = "Automático"
            default: autoPrefix = s.followSystemLanguage
            }
            let detected = resolvedAutoRegion ?? region.resolved
            if detected == .none {
                return autoPrefix
            }
            return "\(autoPrefix) (\(holidayRegionName(detected, language: language)))"
        case .none:
            switch language {
            case .zhHans: return "不显示法定放假"
            case .zhHant: return "不顯示法定放假"
            case .ja: return "表示しない"
            case .ko: return "표시 안 함"
            case .de: return "Aus"
            case .fr: return "Désactivé"
            case .es: return "Desactivado"
            case .pl: return "Wyłączone"
            case .ptBR: return "Desativado"
            case .uk: return "Вимкнено"
            case .ru: return "Выключено"
            case .en: return "Off"
            }
        case .cn:
            switch language {
            case .zhHans: return "中国大陆"
            case .zhHant: return "中國大陸"
            case .en: return "Mainland China"
            default: return language.locale.localizedString(forRegionCode: "CN") ?? "China"
            }
        case .hk:
            switch language {
            case .zhHans: return "中国香港"
            case .zhHant: return "中國香港"
            case .en: return "Hong Kong"
            default: return language.locale.localizedString(forRegionCode: "HK") ?? "Hong Kong"
            }
        case .tw:
            switch language {
            case .zhHans: return "中国台湾"
            case .zhHant: return "中國臺灣"
            case .en: return "Taiwan"
            default: return language.locale.localizedString(forRegionCode: "TW") ?? "Taiwan"
            }
        default:
            return language.locale.localizedString(forRegionCode: region.rawValue) ?? region.rawValue
        }
    }

    public static func statutoryScheduleDescription(region rawRegion: HolidayRegion, language: ResolvedLanguage) -> String {
        let region = rawRegion.resolved
        if region == .cn {
            return strings(for: language).statutoryDataLabel
        }
        let country = holidayRegionName(region, language: language)
        let span = region.bundledYearRangeDescription
        switch language {
        case .zhHans: return "法定公休数据：\(country)（内置 \(span) + 算法兜底）"
        case .zhHant: return "法定公休資料：\(country)（內建 \(span) + 演算法兜底）"
        case .ja: return "祝日データ：\(country)（\(span) 内蔵）"
        case .ko: return "공휴일 데이터: \(country) (\(span) 내장)"
        case .de: return "Feiertagsdaten: \(country) (\(span) integriert)"
        case .fr: return "Jours fériés : \(country) (\(span) inclus)"
        case .es: return "Días festivos: \(country) (\(span) incluidos)"
        case .pl: return "Dni wolne: \(country) (\(span) wbudowane)"
        case .ptBR: return "Feriados: \(country) (\(span) incluídos)"
        case .uk: return "Свята: \(country) (\(span) вбудовано)"
        case .ru: return "Праздники: \(country) (\(span) встроено)"
        case .en: return "Public holidays: \(country) (\(span) bundled)"
        }
    }

    public static func aboutAuthorLabel(in language: ResolvedLanguage) -> String {
        switch language {
        case .zhHans, .zhHant: return "作者：Yun"
        case .ja: return "作者: Yun"
        case .ko: return "개발: Yun"
        case .de: return "Entwickelt von Yun"
        case .fr: return "Créé par Yun"
        case .es: return "Creado por Yun"
        case .pl: return "Autor: Yun"
        case .ptBR: return "Criado por Yun"
        case .uk, .ru: return "Автор: Yun"
        case .en: return "Created by Yun"
        }
    }

    public static func localAccountName(in language: ResolvedLanguage) -> String {
        switch language {
        case .zhHans: return "本地日历"
        case .zhHant: return "本機日曆"
        case .ja: return "ローカル"
        case .ko: return "로컬"
        case .de: return "Lokal"
        case .fr: return "Local"
        case .es: return "Local"
        case .pl: return "Lokalny"
        case .ptBR: return "Local"
        case .uk: return "Локальний"
        case .ru: return "Локальный"
        case .en: return "On My Mac"
        }
    }

    public static func materialName(_ material: PopoverMaterialOption, language: ResolvedLanguage) -> String {
        let s = strings(for: language)
        if material == .opaque { return s.materialOpaque }
        switch (material, language) {
        case (.ultraThin, .zhHans): return "极薄毛玻璃 (Ultra Thin)"
        case (.thin, .zhHans): return "轻薄毛玻璃 (Thin)"
        case (.regular, .zhHans): return "标准毛玻璃 (Regular)"
        case (.thick, .zhHans): return "厚重毛玻璃 (Thick)"
        case (.ultraThin, .zhHant): return "極薄毛玻璃 (Ultra Thin)"
        case (.thin, .zhHant): return "輕薄毛玻璃 (Thin)"
        case (.regular, .zhHant): return "標準毛玻璃 (Regular)"
        case (.thick, .zhHant): return "厚重毛玻璃 (Thick)"
        case (.ultraThin, .ja): return "極薄ブラー (Ultra Thin)"
        case (.thin, .ja): return "薄めブラー (Thin)"
        case (.regular, .ja): return "標準ブラー (Regular)"
        case (.thick, .ja): return "厚めブラー (Thick)"
        case (.ultraThin, .ko): return "초박형 블러 (Ultra Thin)"
        case (.thin, .ko): return "얇은 블러 (Thin)"
        case (.regular, .ko): return "표준 블러 (Regular)"
        case (.thick, .ko): return "두꺼운 블러 (Thick)"
        case (.ultraThin, .de): return "Sehr dünn (Ultra Thin)"
        case (.thin, .de): return "Dünn (Thin)"
        case (.regular, .de): return "Standard (Regular)"
        case (.thick, .de): return "Stark (Thick)"
        case (.ultraThin, .fr): return "Très fin (Ultra Thin)"
        case (.thin, .fr): return "Fin (Thin)"
        case (.regular, .fr): return "Standard (Regular)"
        case (.thick, .fr): return "Épais (Thick)"
        case (.ultraThin, .es): return "Ultrafino (Ultra Thin)"
        case (.thin, .es): return "Fino (Thin)"
        case (.regular, .es): return "Estándar (Regular)"
        case (.thick, .es): return "Grueso (Thick)"
        case (.ultraThin, .pl): return "Bardzo cienki (Ultra Thin)"
        case (.thin, .pl): return "Cienki (Thin)"
        case (.regular, .pl): return "Standardowy (Regular)"
        case (.thick, .pl): return "Gruby (Thick)"
        case (.ultraThin, .ptBR): return "Ultrafino (Ultra Thin)"
        case (.thin, .ptBR): return "Fino (Thin)"
        case (.regular, .ptBR): return "Padrão (Regular)"
        case (.thick, .ptBR): return "Espesso (Thick)"
        case (.ultraThin, .uk): return "Ультратонкий (Ultra Thin)"
        case (.thin, .uk): return "Тонкий (Thin)"
        case (.regular, .uk): return "Стандартний (Regular)"
        case (.thick, .uk): return "Щільний (Thick)"
        case (.ultraThin, .ru): return "Ультратонкий (Ultra Thin)"
        case (.thin, .ru): return "Тонкий (Thin)"
        case (.regular, .ru): return "Стандартный (Regular)"
        case (.thick, .ru): return "Плотный (Thick)"
        case (.ultraThin, .en): return "Ultra Thin"
        case (.thin, .en): return "Thin"
        case (.regular, .en): return "Regular"
        case (.thick, .en): return "Thick"
        case (.opaque, _): return s.materialOpaque
        }
    }

    public static func stripInlineShortcutHint(_ title: String) -> String {
        guard let parenIdx = title.range(of: " (") else { return title }
        return String(title[..<parenIdx.lowerBound])
    }

    public static func meetingServiceName(_ service: MeetingService, language: ResolvedLanguage) -> String {
        switch service {
        case .tencentMeeting:
            return language.isChineseFamily ? "腾讯会议" : "Tencent Meeting"
        case .feishu:
            return language.isChineseFamily ? "飞书会议" : "Lark / Feishu"
        case .dingTalk:
            return language.isChineseFamily ? "钉钉会议" : "DingTalk"
        case .teams: return "Microsoft Teams"
        case .zoom: return "Zoom"
        case .googleMeet: return "Google Meet"
        case .webex: return "Webex"
        }
    }

    // MARK: - Locked Thread-Safe Date Template & Pattern Formatters

    private static let formatterLock = NSLock()
    nonisolated(unsafe) private static var templateCache: [String: DateFormatter] = [:]

    private static func formatWithCachedTemplate(
        template: String,
        date: Date,
        locale: Locale,
        timeZone: TimeZone = .current
    ) -> String {
        let key = "T|\(template)|\(locale.identifier)|\(timeZone.identifier)"
        formatterLock.lock()
        defer { formatterLock.unlock() }
        let formatter: DateFormatter
        if let existing = templateCache[key] {
            formatter = existing
        } else {
            if templateCache.count > 48 {
                templateCache.removeAll(keepingCapacity: true)
            }
            let f = DateFormatter()
            f.locale = locale
            f.timeZone = timeZone
            f.setLocalizedDateFormatFromTemplate(template)
            templateCache[key] = f
            formatter = f
        }
        return formatter.string(from: date)
    }

    private static func formatWithCachedPattern(
        pattern: String,
        date: Date,
        locale: Locale,
        timeZone: TimeZone = .current
    ) -> String {
        let key = "P|\(pattern)|\(locale.identifier)|\(timeZone.identifier)"
        formatterLock.lock()
        defer { formatterLock.unlock() }
        let formatter: DateFormatter
        if let existing = templateCache[key] {
            formatter = existing
        } else {
            if templateCache.count > 48 {
                templateCache.removeAll(keepingCapacity: true)
            }
            let f = DateFormatter()
            f.locale = locale
            f.timeZone = timeZone
            f.dateFormat = pattern
            templateCache[key] = f
            formatter = f
        }
        return formatter.string(from: date)
    }

    // MARK: - 1. English (en)
    public static let en = L10nStrings(
        followSystemLanguage: "System Default",
        languageLabel: "Language",
        todayShort: "Today",
        backToToday: "Back to Today (Space)",
        join: "Join",
        create: "Create",
        saveChanges: "Save Changes",
        cancel: "Cancel",
        done: "Done",
        edit: "Edit…",
        delete: "Delete…",
        ongoing: "LIVE",
        allDay: "All-day",
        reminderShort: "Todo",
        untitledEvent: "(Untitled Event)",
        untitledReminder: "(Untitled Reminder)",
        weekColumnHeader: "Wk",
        offDayBadge: "OFF",
        workDayBadge: "WRK",
        jumpYearMonthTooltip: "Jump to Year / Month (G)",
        pinnedTooltip: "Pinned on desktop — click to unpin (P)",
        previousMonthTooltip: "Previous Month ([)",
        nextMonthTooltip: "Next Month (])",
        quickCreateTooltip: "Natural-Language Quick Entry (N)",
        openFullEditorTooltip: "Open Full Event Editor",
        newEventWindowMenu: "New Event Window… (⌘N)",
        collapseQuickEntryMenu: "Hide Quick Entry Bar",
        expandQuickEntryMenu: "Quick Natural-Language Entry (N)",
        hideAgendaListMenu: "Hide Agenda List (Compact Calendar)",
        showAgendaListMenu: "Show Agenda List",
        unpinFromDesktopMenu: "Unpin from Desktop (P)",
        pinToDesktopMenu: "Pin Panel on Desktop (P)",
        preferencesMenu: "Settings… (⌘,)",
        quitTokiMenu: "Quit Toki",
        openCalendarPanelMenu: "Open Toki Calendar",
        closeCalendarPanelMenu: "Close Calendar Panel",
        createEventOnDayMenu: "New Event on This Day…",
        jumpButton: "Go",
        quickEntryPlaceholder: "e.g. Review tomorrow from 15:00 to 16:00 /work or !todo",
        tokenTitle: "Title",
        tokenDate: "Date",
        tokenTime: "Time",
        tokenDuration: "Duration",
        tokenCalendar: "Calendar",
        openSettingsButton: "Settings",
        authorizeCalendarBanner: "Grant Calendar access to sync events & meetings",
        authorizeButton: "Authorize",
        openPrivacySettingsButton: "Privacy Settings",
        quickAlertMenu: "Quick Alert",
        alertNone: "None",
        alertAtTime: "At time of event",
        alert5m: "5 minutes before",
        alert15m: "15 minutes before",
        alert30m: "30 minutes before",
        alert1h: "1 hour before",
        alert1d: "1 day before",
        copySummaryMenu: "Copy Event Summary",
        recurringDeletePrompt: "This is a recurring event. Choose delete scope:",
        deleteThisOnly: "This Event Only",
        deleteAllFuture: "All Future Events",
        newEventWindowTitle: "New Event",
        editEventWindowTitle: "Edit Event",
        eventSegment: "Event",
        reminderSegment: "Reminder",
        smartFillPlaceholder: "Smart fill: Friday 14:00-15:30 Design review /work",
        eventTitlePlaceholder: "Event title",
        reminderTitlePlaceholder: "Reminder title",
        locationOrLinkPlaceholder: "Location or meeting link",
        startTimeLabel: "Starts",
        dueTimeLabel: "Due",
        endTimeLabel: "Ends",
        urlPlaceholder: "URL (e.g. video meeting link)",
        eventKitSyncHint: "Changes sync automatically via macOS EventKit",
        settingsWindowTitle: "Toki Settings",
        tabGeneral: "General",
        tabCalendar: "Calendar",
        tabSchedule: "Agenda",
        tabMenuBar: "Menu Bar",
        tabAbout: "About",
        groupApplication: "Application",
        launchAtLogin: "Launch at Login",
        groupShortcuts: "Keyboard Shortcuts",
        enableGlobalHotKey: "Enable Global Shortcut",
        toggleTokiHotKey: "Toggle Toki Panel",
        recordShortcutPrompt: "Press shortcut (Esc to cancel)…",
        keyboardNavigationTitle: "In-Panel Keyboard Navigation",
        keyboardNavigationDesc: "Space Today · ←/→ ±1 Day · ↑/↓ ±1 Week · [/] ±1 Month · N Quick Entry · G Jump · P Pin · J Join Meeting",
        groupAppearance: "Appearance",
        themeMode: "Theme",
        themeLight: "Light",
        themeDark: "Dark",
        themeSystem: "System",
        windowTranslucent: "Translucent Vibrancy",
        backgroundMaterial: "Vibrancy Material",
        materialOpaque: "Opaque",
        groupCalendarView: "Calendar Grid",
        weekStartsOn: "First Day of Week",
        sunday: "Sunday",
        monday: "Monday",
        saturday: "Saturday",
        weekdaySymbolStyleLabel: "Weekday Header Style",
        weekdayStyleShort: "Short (Localized)",
        weekdayStyleVeryShort: "Compact (1-char)",
        weekdayStyleEnglish: "English (Sun / Mon)",
        showEventDots: "Show Colored Event Dots",
        showWeekNumbersColumn: "Show ISO Week Numbers Column",
        rememberLastMonth: "Remember Last Viewed Month",
        groupLunarAndHolidays: "Lunar Almanac & Statutory Holidays",
        holidayRegionLabel: "Public Holiday Region",
        showLunarCalendar: "Show Chinese Lunar Dates",
        showSolarTermsAndHolidays: "Show 24 Solar Terms & Statutory Badges",
        statutoryDataLabel: "Statutory Holiday Schedule (2015–2027 bundled)",
        syncingButton: "Syncing…",
        syncOnlineButton: "Update Online",
        syncInProgressMsg: "Syncing statutory holiday schedule from holiday-cn…",
        syncUpToDateMsg: "Holiday schedule is up to date (2015–2027 bundled).",
        groupAgendaList: "Agenda Timeline",
        showAgendaListToggle: "Show Agenda List (off for compact grid)",
        agendaDaysSpan: "Agenda Lookahead Span",
        showWeekInSectionHeader: "Show Week Number in Day Headers",
        integrateRemindersToggle: "Include Apple Reminders in Timeline",
        groupNewEventDefaults: "New Event Defaults",
        defaultCalendarLabel: "Default Calendar",
        followSystemDefault: "System Default",
        defaultDurationLabel: "Default Duration",
        groupSystemSync: "System Sync & Calendars",
        calendarPermissionLabel: "Calendars Access",
        reminderPermissionLabel: "Reminders Access",
        subscribedCalendarsLabel: "Visible Calendars (iCloud / Google / Exchange)",
        manageButton: "Manage",
        permissionAuthorized: "Authorized",
        permissionRequest: "Grant Access",
        permissionGoToSettings: "Open System Settings",
        manageCalendarsSheetTitle: "Visible Calendars & Reminder Lists",
        noCalendarsFoundHint: "No calendars found. Please grant Calendar or Reminders access first.",
        groupMenuBarDisplay: "Menu Bar Item",
        menuBarModeLabel: "Display Mode",
        modeIconAndClock: "Icon + Clock",
        modeIconOnly: "Icon Only",
        modeClockOnly: "Clock Text Only",
        iconStyleLabel: "Dynamic Date Icon Style",
        iconStyleBox: "Date Box [30]",
        iconStyleHeader: "Calendar Top Bar [30]",
        iconStyleWeekday: "Stacked Weekday [30]",
        iconStyleMinimal: "Minimal Symbol",
        showNextMeetingCountdown: "Show Next Event Title & Countdown",
        groupStatusBarClock: "Status Bar Clock & Timezones",
        enableCustomFormat: "Use Custom Format (Emoji & Multi-Timezone)",
        customFormatPlaceholder: "e.g. EEE MMM d HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "Presets:",
        presetStandard: "Standard",
        presetSeconds: "With Seconds",
        presetDualUTC: "Dual UTC",
        presetNewYork: "New York",
        showDateToggle: "Show Date",
        showWeekdayToggle: "Show Weekday",
        use24HourToggle: "Use 24-Hour Clock",
        showAMPMToggle: "Show AM / PM",
        showSecondsToggle: "Show Seconds",
        groupPanelHeaderClock: "Panel Top Clock Strip",
        showPanelClockToggle: "Show Live Digital Clock in Panel Header",
        secondaryTimeZoneLabel: "Secondary Timezone (e.g. UTC / Asia/Tokyo)",
        secondaryTimeZonePlaceholder: "e.g. UTC",
        aboutBuildSubtitle: "Swift 6 Native Build (macOS 15+)",
        aboutPrivacyBullet: "100% local & zero telemetry — two-way sync via native macOS EventKit",
        aboutAlmanacBullet: "Chinese lunar almanac, Meeus 24 solar terms & 2015–2027 statutory badges",
        aboutMeetingBullet: "Bilingual quick entry + one-click join for Zoom, Teams, Meet, Lark & Tencent",
        aboutURLSchemeBullet: "URL automation: open toki://date/2026-12-31 or toki://today",
        aboutCreditsBullet: "Acknowledgments to MacCalendar and holiday-cn open-source projects",
        checkForUpdatesButton: "Check for Updates",
        checkingForUpdatesButton: "Checking…",
        upToDateStatus: "You’re on the latest version",
        downloadUpdateButton: "Download",
        repeatLabel: "Repeat",
        endRepeatLabel: "End Repeat",
        openInMapsButton: "Maps",
        attendeesHeader: "Attendees",
        unnamedParticipant: "Participant",
        organizerBadge: "Organizer",
        youBadge: "You",
        groupDesktopWidget: "Desktop Widget",
        showDesktopWidgetToggle: "Show Widget on Desktop",
        widgetSizeLabel: "Widget Size",
        widgetDescription: "Calendar, lunar almanac, statutory holidays, and upcoming agenda.",
        errCalendarDenied: "Calendar access is not granted. Enable it in System Settings → Privacy & Security → Calendars.",
        errReminderDenied: "Reminders access is not granted. Enable it in System Settings → Privacy & Security → Reminders.",
        errNoWritableCalendar: "No writable calendar or reminder list found.",
        errItemNotFound: "Target event or reminder could not be found.",
        errEmptyTitle: "Title cannot be empty."
    )

    // MARK: - 2. Simplified Chinese (zh-Hans)
    public static let zhHans = L10nStrings(
        followSystemLanguage: "跟随系统",
        languageLabel: "界面语言",
        todayShort: "今",
        backToToday: "回到今天 (Space)",
        join: "加入",
        create: "创建",
        saveChanges: "保存修改",
        cancel: "取消",
        done: "完成",
        edit: "编辑…",
        delete: "删除…",
        ongoing: "进行中",
        allDay: "全天",
        reminderShort: "待办",
        untitledEvent: "（无标题日程）",
        untitledReminder: "（未命名提醒）",
        weekColumnHeader: "周",
        offDayBadge: "休",
        workDayBadge: "班",
        jumpYearMonthTooltip: "点击快速跳转年/月（快捷键 G）",
        pinnedTooltip: "已钉在桌面，点击取消（P）",
        previousMonthTooltip: "上个月（[）",
        nextMonthTooltip: "下个月（]）",
        quickCreateTooltip: "自然语言快速创建（N）",
        openFullEditorTooltip: "展开完整新建日程窗口",
        newEventWindowMenu: "新建日程窗口… (⌘N)",
        collapseQuickEntryMenu: "收起自然语言速记栏",
        expandQuickEntryMenu: "自然语言快速创建 (N)",
        hideAgendaListMenu: "隐藏日程列表（纯日历模式）",
        showAgendaListMenu: "显示日程列表",
        unpinFromDesktopMenu: "取消钉在桌面 (P)",
        pinToDesktopMenu: "钉在桌面悬浮 (P)",
        preferencesMenu: "偏好设置… (⌘,)",
        quitTokiMenu: "退出 Toki",
        openCalendarPanelMenu: "打开 Toki 日历",
        closeCalendarPanelMenu: "收起日历面板",
        createEventOnDayMenu: "在此日新建日程…",
        jumpButton: "跳转",
        quickEntryPlaceholder: "如：明天 15:00-16:00 架构评审 /工作 或 !待办",
        tokenTitle: "标题",
        tokenDate: "日期",
        tokenTime: "时间",
        tokenDuration: "时长",
        tokenCalendar: "日历",
        openSettingsButton: "打开设置",
        authorizeCalendarBanner: "授权系统日历以同步日程与会议",
        authorizeButton: "授权日历",
        openPrivacySettingsButton: "打开隐私设置",
        quickAlertMenu: "快捷提醒",
        alertNone: "无提醒",
        alertAtTime: "事件发生时",
        alert5m: "5 分钟前",
        alert15m: "15 分钟前",
        alert30m: "30 分钟前",
        alert1h: "1 小时前",
        alert1d: "1 天前",
        copySummaryMenu: "复制日程摘要",
        recurringDeletePrompt: "此日程为重复日程，请选择删除范围：",
        deleteThisOnly: "仅此日程",
        deleteAllFuture: "将来所有日程",
        newEventWindowTitle: "新建日程",
        editEventWindowTitle: "编辑日程",
        eventSegment: "日程",
        reminderSegment: "提醒事项",
        smartFillPlaceholder: "智能填充：如 周五 14:00-15:30 评审会 /工作",
        eventTitlePlaceholder: "日程标题",
        reminderTitlePlaceholder: "提醒事项标题",
        locationOrLinkPlaceholder: "地点或会议链接",
        startTimeLabel: "开始",
        dueTimeLabel: "截止",
        endTimeLabel: "结束",
        urlPlaceholder: "URL（如会议链接）",
        eventKitSyncHint: "更改将通过系统 EventKit 自动同步至所属账户",
        settingsWindowTitle: "Toki 偏好设置",
        tabGeneral: "通用",
        tabCalendar: "日历",
        tabSchedule: "日程",
        tabMenuBar: "菜单栏",
        tabAbout: "关于",
        groupApplication: "应用程序",
        launchAtLogin: "开机启动",
        groupShortcuts: "快捷键",
        enableGlobalHotKey: "启用全局呼出热键",
        toggleTokiHotKey: "打开 / 收起 Toki",
        recordShortcutPrompt: "请按下组合键 (Esc 取消)…",
        keyboardNavigationTitle: "面板内键盘导航流",
        keyboardNavigationDesc: "Space 回到今天 · ←/→ 前后一天 · ↑/↓ 前后一周 · [/] 前后一月 · N 自然语言新建 · G 年月跳转 · P 钉住桌面 · J 一键入会",
        groupAppearance: "外观",
        themeMode: "主题模式",
        themeLight: "浅色",
        themeDark: "深色",
        themeSystem: "系统",
        windowTranslucent: "窗口毛玻璃透明",
        backgroundMaterial: "背景材质",
        materialOpaque: "纯色不透明",
        groupCalendarView: "日历视图",
        weekStartsOn: "星期开始于",
        sunday: "星期日",
        monday: "星期一",
        saturday: "星期六",
        weekdaySymbolStyleLabel: "星期符号样式",
        weekdayStyleShort: "周日 / 周一",
        weekdayStyleVeryShort: "日 / 一",
        weekdayStyleEnglish: "Sun / Mon",
        showEventDots: "显示事件彩色圆点",
        showWeekNumbersColumn: "月历左侧显示周数列",
        rememberLastMonth: "记住上次展示的月份",
        groupLunarAndHolidays: "中式农历与法定节假日",
        holidayRegionLabel: "法定节假日地区",
        showLunarCalendar: "显示农历",
        showSolarTermsAndHolidays: "显示二十四节气与法定休/班角标",
        statutoryDataLabel: "国务院法定放假调休数据（内置 2015–2027）",
        syncingButton: "同步中…",
        syncOnlineButton: "在线更新数据",
        syncInProgressMsg: "正在从 holiday-cn 同步最新国务院放假调休数据…",
        syncUpToDateMsg: "当前已是最新数据（内置 2015–2027 年）。",
        groupAgendaList: "议程列表",
        showAgendaListToggle: "显示日程列表（关闭则为紧凑日历模式）",
        agendaDaysSpan: "日程展示天数",
        showWeekInSectionHeader: "分组头显示周数",
        integrateRemindersToggle: "同屏整合系统「提醒事项」待办",
        groupNewEventDefaults: "新建日程默认值",
        defaultCalendarLabel: "默认日历",
        followSystemDefault: "跟随系统默认",
        defaultDurationLabel: "默认日程时长",
        groupSystemSync: "系统同步与账户日历管理",
        calendarPermissionLabel: "日历访问授权",
        reminderPermissionLabel: "提醒事项访问授权",
        subscribedCalendarsLabel: "已订阅日历筛选（iCloud / Google / Exchange 等）",
        manageButton: "管理",
        permissionAuthorized: "已授权",
        permissionRequest: "请求授权",
        permissionGoToSettings: "前往系统设置开启",
        manageCalendarsSheetTitle: "管理显示的日历与待办列表",
        noCalendarsFoundHint: "暂未读取到日历源，请先确认已开启系统日历或提醒事项访问权限。",
        groupMenuBarDisplay: "菜单栏展示",
        menuBarModeLabel: "菜单栏模式",
        modeIconAndClock: "图标 + 时间",
        modeIconOnly: "仅图标",
        modeClockOnly: "仅时间文字",
        iconStyleLabel: "动态日期图标样式",
        iconStyleBox: "数字方框 [30]",
        iconStyleHeader: "台历顶栏 [30]",
        iconStyleWeekday: "星期双行 [周/30]",
        iconStyleMinimal: "极简日历图标",
        showNextMeetingCountdown: "显示下一场会议标题与倒计时",
        groupStatusBarClock: "状态栏时钟与多时区",
        enableCustomFormat: "启用自定义格式（支持 Emoji 与多时区）",
        customFormatPlaceholder: "例如：MM月dd日 EEE HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "快捷模板：",
        presetStandard: "标准日期",
        presetSeconds: "含秒钟",
        presetDualUTC: "双时区 UTC",
        presetNewYork: "美东联动",
        showDateToggle: "显示日期",
        showWeekdayToggle: "显示星期",
        use24HourToggle: "使用 24 小时制",
        showAMPMToggle: "显示上午 / 下午",
        showSecondsToggle: "显示秒钟",
        groupPanelHeaderClock: "面板顶部精准时钟条",
        showPanelClockToggle: "在弹出面板顶部显示大号时钟与干支农历",
        secondaryTimeZoneLabel: "面板副时区（留空隐藏，如 UTC / Asia/Tokyo）",
        secondaryTimeZonePlaceholder: "如 UTC",
        aboutBuildSubtitle: "Swift 6 原生构建 (macOS 15+)",
        aboutPrivacyBullet: "纯本地零追踪运行：直接通过系统 EventKit 双向同步所有日历与提醒事项",
        aboutAlmanacBullet: "内置农历、天干地支生肖、Meeus 天文二十四节气与 2015–2027 法定班休角标",
        aboutMeetingBullet: "中英双语自然语言日程速记 + 腾讯会议 / 飞书 / 钉钉 / Zoom / Teams 一键入会",
        aboutURLSchemeBullet: "支持外部自动化跳转：open toki://date/2026-12-31 或 toki://today",
        aboutCreditsBullet: "致敬 MacCalendar 与 holiday-cn 开源项目",
        checkForUpdatesButton: "检查更新",
        checkingForUpdatesButton: "正在检查…",
        upToDateStatus: "当前已是最新版本",
        downloadUpdateButton: "前往下载",
        repeatLabel: "重复",
        endRepeatLabel: "结束重复",
        openInMapsButton: "地图",
        attendeesHeader: "参会人",
        unnamedParticipant: "参会者",
        organizerBadge: "组织者",
        youBadge: "我",
        groupDesktopWidget: "桌面小组件",
        showDesktopWidgetToggle: "在桌面显示常驻小组件",
        widgetSizeLabel: "小组件尺寸",
        widgetDescription: "月历、农历节气、法定节假日与近期日程一览。",
        errCalendarDenied: "尚未获得系统日历读写权限，请在「系统设置 → 隐私与安全性 → 日历」中开启授权。",
        errReminderDenied: "尚未获得提醒事项读写权限，请在「系统设置 → 隐私与安全性 → 提醒事项」中开启授权。",
        errNoWritableCalendar: "未找到可写入的日历或提醒列表。",
        errItemNotFound: "未找到对应的系统日程或提醒事项（可能已被外部删除）。",
        errEmptyTitle: "标题不能为空。"
    )

    // MARK: - 3. Traditional Chinese (zh-Hant)
    public static let zhHant = L10nStrings(
        followSystemLanguage: "跟隨系統",
        languageLabel: "介面語言",
        todayShort: "今",
        backToToday: "回到今天 (Space)",
        join: "加入",
        create: "建立",
        saveChanges: "儲存修改",
        cancel: "取消",
        done: "完成",
        edit: "編輯…",
        delete: "刪除…",
        ongoing: "進行中",
        allDay: "整天",
        reminderShort: "待辦",
        untitledEvent: "（無標題行程）",
        untitledReminder: "（未命名提醒）",
        weekColumnHeader: "週",
        offDayBadge: "休",
        workDayBadge: "班",
        jumpYearMonthTooltip: "點擊快速跳轉年/月（快捷鍵 G）",
        pinnedTooltip: "已釘選於桌面，點擊取消（P）",
        previousMonthTooltip: "上個月（[）",
        nextMonthTooltip: "下個月（]）",
        quickCreateTooltip: "自然語言快速建立（N）",
        openFullEditorTooltip: "展開完整新增行程視窗",
        newEventWindowMenu: "新增行程視窗… (⌘N)",
        collapseQuickEntryMenu: "收起自然語言速記欄",
        expandQuickEntryMenu: "自然語言快速建立 (N)",
        hideAgendaListMenu: "隱藏行程列表（精簡月曆模式）",
        showAgendaListMenu: "顯示行程列表",
        unpinFromDesktopMenu: "取消釘選於桌面 (P)",
        pinToDesktopMenu: "釘選於桌面懸浮 (P)",
        preferencesMenu: "偏好設定… (⌘,)",
        quitTokiMenu: "結束 Toki",
        openCalendarPanelMenu: "打開 Toki 日曆",
        closeCalendarPanelMenu: "收起日曆面板",
        createEventOnDayMenu: "在此日新增行程…",
        jumpButton: "跳轉",
        quickEntryPlaceholder: "例如：明天 15:00-16:00 架構評審 /工作 或 !待辦",
        tokenTitle: "標題",
        tokenDate: "日期",
        tokenTime: "時間",
        tokenDuration: "時長",
        tokenCalendar: "日曆",
        openSettingsButton: "打開設定",
        authorizeCalendarBanner: "授權系統日曆以同步行程與會議",
        authorizeButton: "授權日曆",
        openPrivacySettingsButton: "打開隱私權設定",
        quickAlertMenu: "快速提醒",
        alertNone: "無提醒",
        alertAtTime: "事件發生時",
        alert5m: "5 分鐘前",
        alert15m: "15 分鐘前",
        alert30m: "30 分鐘前",
        alert1h: "1 小時前",
        alert1d: "1 天前",
        copySummaryMenu: "拷貝行程摘要",
        recurringDeletePrompt: "此行程為重複行程，請選擇刪除範圍：",
        deleteThisOnly: "僅此行程",
        deleteAllFuture: "將來所有行程",
        newEventWindowTitle: "新增行程",
        editEventWindowTitle: "編輯行程",
        eventSegment: "行程",
        reminderSegment: "提醒事項",
        smartFillPlaceholder: "智慧填入：如 週五 14:00-15:30 評審會 /工作",
        eventTitlePlaceholder: "行程標題",
        reminderTitlePlaceholder: "提醒事項標題",
        locationOrLinkPlaceholder: "地點或會議連結",
        startTimeLabel: "開始",
        dueTimeLabel: "截止",
        endTimeLabel: "結束",
        urlPlaceholder: "URL（如會議連結）",
        eventKitSyncHint: "變更將透過系統 EventKit 自動同步至所屬帳戶",
        settingsWindowTitle: "Toki 偏好設定",
        tabGeneral: "一般",
        tabCalendar: "日曆",
        tabSchedule: "行程",
        tabMenuBar: "選單列",
        tabAbout: "關於",
        groupApplication: "應用程式",
        launchAtLogin: "登入時自動啟動",
        groupShortcuts: "快捷鍵",
        enableGlobalHotKey: "啟用全域呼叫快捷鍵",
        toggleTokiHotKey: "打開 / 收起 Toki",
        recordShortcutPrompt: "請按下組合鍵 (Esc 取消)…",
        keyboardNavigationTitle: "面板內鍵盤導覽",
        keyboardNavigationDesc: "Space 回到今天 · ←/→ 前後一天 · ↑/↓ 前後一週 · [/] 前後一月 · N 自然語言新增 · G 年月跳轉 · P 釘選桌面 · J 一鍵入會",
        groupAppearance: "外觀",
        themeMode: "主題模式",
        themeLight: "淺色",
        themeDark: "深色",
        themeSystem: "系統",
        windowTranslucent: "視窗毛玻璃透明",
        backgroundMaterial: "背景材質",
        materialOpaque: "純色不透明",
        groupCalendarView: "日曆檢視",
        weekStartsOn: "每週開始於",
        sunday: "星期日",
        monday: "星期一",
        saturday: "星期六",
        weekdaySymbolStyleLabel: "星期符號樣式",
        weekdayStyleShort: "週日 / 週一",
        weekdayStyleVeryShort: "日 / 一",
        weekdayStyleEnglish: "Sun / Mon",
        showEventDots: "顯示事件彩色圓點",
        showWeekNumbersColumn: "月曆左側顯示週數欄",
        rememberLastMonth: "記住上次顯示的月份",
        groupLunarAndHolidays: "農曆與法定節假日",
        holidayRegionLabel: "法定節假日地區",
        showLunarCalendar: "顯示農曆",
        showSolarTermsAndHolidays: "顯示二十四節氣與法定休/班角標",
        statutoryDataLabel: "法定放假調休資料（內建 2015–2027）",
        syncingButton: "同步中…",
        syncOnlineButton: "線上更新資料",
        syncInProgressMsg: "正在從 holiday-cn 同步最新放假調休資料…",
        syncUpToDateMsg: "目前已是最新資料（內建 2015–2027 年）。",
        groupAgendaList: "行程列表",
        showAgendaListToggle: "顯示行程列表（關閉則為精簡月曆模式）",
        agendaDaysSpan: "行程顯示天數",
        showWeekInSectionHeader: "分組標題顯示週數",
        integrateRemindersToggle: "同屏整合系統「提醒事項」待辦",
        groupNewEventDefaults: "新增行程預設值",
        defaultCalendarLabel: "預設日曆",
        followSystemDefault: "跟隨系統預設",
        defaultDurationLabel: "預設行程時長",
        groupSystemSync: "系統同步與帳戶日曆管理",
        calendarPermissionLabel: "日曆存取授權",
        reminderPermissionLabel: "提醒事項存取授權",
        subscribedCalendarsLabel: "已訂閱日曆篩選（iCloud / Google / Exchange 等）",
        manageButton: "管理",
        permissionAuthorized: "已授權",
        permissionRequest: "請求授權",
        permissionGoToSettings: "前往系統設定開啟",
        manageCalendarsSheetTitle: "管理顯示的日曆與待辦列表",
        noCalendarsFoundHint: "暫未讀取到日曆來源，請先確認已開啟系統日曆或提醒事項存取權限。",
        groupMenuBarDisplay: "選單列顯示",
        menuBarModeLabel: "選單列模式",
        modeIconAndClock: "圖示 + 時間",
        modeIconOnly: "僅圖示",
        modeClockOnly: "僅時間文字",
        iconStyleLabel: "動態日期圖示樣式",
        iconStyleBox: "數字方框 [30]",
        iconStyleHeader: "桌曆頂欄 [30]",
        iconStyleWeekday: "星期雙行 [週/30]",
        iconStyleMinimal: "極簡日曆圖示",
        showNextMeetingCountdown: "顯示下一場會議標題與倒數計時",
        groupStatusBarClock: "選單列時鐘與多時區",
        enableCustomFormat: "啟用自訂格式（支援 Emoji 與多時區）",
        customFormatPlaceholder: "例如：MM月dd日 EEE HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "快速範本：",
        presetStandard: "標準日期",
        presetSeconds: "含秒鐘",
        presetDualUTC: "雙時區 UTC",
        presetNewYork: "美東連動",
        showDateToggle: "顯示日期",
        showWeekdayToggle: "顯示星期",
        use24HourToggle: "使用 24 小時制",
        showAMPMToggle: "顯示上午 / 下午",
        showSecondsToggle: "顯示秒鐘",
        groupPanelHeaderClock: "面板頂部精準時鐘列",
        showPanelClockToggle: "在彈出面板頂部顯示大號時鐘與干支農曆",
        secondaryTimeZoneLabel: "面板副時區（留空隱藏，如 UTC / Asia/Tokyo）",
        secondaryTimeZonePlaceholder: "如 UTC",
        aboutBuildSubtitle: "Swift 6 原生建置 (macOS 15+)",
        aboutPrivacyBullet: "純本機零追蹤執行：直接透過系統 EventKit 雙向同步所有日曆與提醒事項",
        aboutAlmanacBullet: "內建農曆、天干地支生肖、Meeus 天文二十四節氣與 2015–2027 法定班休角標",
        aboutMeetingBullet: "中英雙語自然語言行程速記 + 騰訊會議 / 飛書 / 釘釘 / Zoom / Teams 一鍵入會",
        aboutURLSchemeBullet: "支援外部自動化跳轉：open toki://date/2026-12-31 或 toki://today",
        aboutCreditsBullet: "致敬 MacCalendar 與 holiday-cn 開源專案",
        checkForUpdatesButton: "檢查更新",
        checkingForUpdatesButton: "正在檢查…",
        upToDateStatus: "目前已是最新版本",
        downloadUpdateButton: "前往下載",
        repeatLabel: "重複",
        endRepeatLabel: "結束重複",
        openInMapsButton: "地圖",
        attendeesHeader: "與會者",
        unnamedParticipant: "與會者",
        organizerBadge: "主辦人",
        youBadge: "我",
        groupDesktopWidget: "桌面小工具",
        showDesktopWidgetToggle: "在桌面顯示常駐小工具",
        widgetSizeLabel: "小工具尺寸",
        widgetDescription: "月曆、農曆節氣、法定節假日與近期行程一覽。",
        errCalendarDenied: "尚未取得系統日曆讀寫權限，請在「系統設定 → 隱私權與安全性 → 日曆」中開啟授權。",
        errReminderDenied: "尚未取得提醒事項讀寫權限，請在「系統設定 → 隱私權與安全性 → 提醒事項」中開啟授權。",
        errNoWritableCalendar: "找不到可寫入的日曆或提醒事項列表。",
        errItemNotFound: "找不到對應的系統行程或提醒事項。",
        errEmptyTitle: "標題不能為空。"
    )

    // MARK: - 4. Japanese (ja)
    public static let ja = L10nStrings(
        followSystemLanguage: "システム設定に従う",
        languageLabel: "表示言語",
        todayShort: "今日",
        backToToday: "今日へ移動 (Space)",
        join: "参加",
        create: "作成",
        saveChanges: "変更を保存",
        cancel: "キャンセル",
        done: "完了",
        edit: "編集…",
        delete: "削除…",
        ongoing: "開催中",
        allDay: "終日",
        reminderShort: "ToDo",
        untitledEvent: "（無題の予定）",
        untitledReminder: "（無題のリマインダー）",
        weekColumnHeader: "週",
        offDayBadge: "休",
        workDayBadge: "出",
        jumpYearMonthTooltip: "年・月を指定して移動 (G)",
        pinnedTooltip: "デスクトップに固定中（クリックで解除 / P）",
        previousMonthTooltip: "前の月 ([)",
        nextMonthTooltip: "次の月 (])",
        quickCreateTooltip: "自然言語で素早く作成 (N)",
        openFullEditorTooltip: "詳細エディタを開く",
        newEventWindowMenu: "新規予定ウィンドウ… (⌘N)",
        collapseQuickEntryMenu: "クイック入力欄を閉じる",
        expandQuickEntryMenu: "自然言語クイック作成 (N)",
        hideAgendaListMenu: "予定リストを隠す（カレンダーのみ）",
        showAgendaListMenu: "予定リストを表示",
        unpinFromDesktopMenu: "デスクトップ固定を解除 (P)",
        pinToDesktopMenu: "デスクトップにピン留め (P)",
        preferencesMenu: "環境設定… (⌘,)",
        quitTokiMenu: "Toki を終了",
        openCalendarPanelMenu: "Toki カレンダーを開く",
        closeCalendarPanelMenu: "カレンダーを閉じる",
        createEventOnDayMenu: "この日に予定を作成…",
        jumpButton: "移動",
        quickEntryPlaceholder: "例: tomorrow from 15 to 16 Review /work または !todo",
        tokenTitle: "件名",
        tokenDate: "日付",
        tokenTime: "時刻",
        tokenDuration: "時間",
        tokenCalendar: "カレンダー",
        openSettingsButton: "設定を開く",
        authorizeCalendarBanner: "予定と会議を同期するにはカレンダー権限を許可してください",
        authorizeButton: "許可",
        openPrivacySettingsButton: "プライバシー設定",
        quickAlertMenu: "通知タイミング",
        alertNone: "なし",
        alertAtTime: "予定の時刻",
        alert5m: "5 分前",
        alert15m: "15 分前",
        alert30m: "30 分前",
        alert1h: "1 時間前",
        alert1d: "1 日前",
        copySummaryMenu: "予定の概要をコピー",
        recurringDeletePrompt: "繰り返し予定の削除範囲を選択してください：",
        deleteThisOnly: "この予定のみ",
        deleteAllFuture: "今後のすべての予定",
        newEventWindowTitle: "新規予定",
        editEventWindowTitle: "予定を編集",
        eventSegment: "予定",
        reminderSegment: "リマインダー",
        smartFillPlaceholder: "スマート入力: Friday 14:00-15:30 Review /work",
        eventTitlePlaceholder: "予定のタイトル",
        reminderTitlePlaceholder: "リマインダーのタイトル",
        locationOrLinkPlaceholder: "場所または会議リンク",
        startTimeLabel: "開始",
        dueTimeLabel: "期限",
        endTimeLabel: "終了",
        urlPlaceholder: "URL（オンライン会議リンクなど）",
        eventKitSyncHint: "変更は macOS EventKit 経由で自動的に同期されます",
        settingsWindowTitle: "Toki 環境設定",
        tabGeneral: "一般",
        tabCalendar: "カレンダー",
        tabSchedule: "予定",
        tabMenuBar: "メニューバー",
        tabAbout: "情報",
        groupApplication: "アプリケーション",
        launchAtLogin: "ログイン時に起動",
        groupShortcuts: "ショートカット",
        enableGlobalHotKey: "グローバルショートカットを有効化",
        toggleTokiHotKey: "Toki を開く / 閉じる",
        recordShortcutPrompt: "キーを入力 (Esc でキャンセル)…",
        keyboardNavigationTitle: "パネル内キーボード操作",
        keyboardNavigationDesc: "Space 今日 · ←/→ 前後1日 · ↑/↓ 前後1週 · [/] 前後1ヶ月 · N クイック作成 · G 年月移動 · P ピン留め · J 会議参加",
        groupAppearance: "外観",
        themeMode: "テーマ",
        themeLight: "ライト",
        themeDark: "ダーク",
        themeSystem: "システム",
        windowTranslucent: "半透明ブラー効果",
        backgroundMaterial: "背景マテリアル",
        materialOpaque: "不透明",
        groupCalendarView: "カレンダー表示",
        weekStartsOn: "週の開始曜日",
        sunday: "日曜日",
        monday: "月曜日",
        saturday: "土曜日",
        weekdaySymbolStyleLabel: "曜日の表記スタイル",
        weekdayStyleShort: "標準（ロケール）",
        weekdayStyleVeryShort: "短縮（1文字）",
        weekdayStyleEnglish: "英語 (Sun / Mon)",
        showEventDots: "予定のカラードットを表示",
        showWeekNumbersColumn: "左端に週番号を表示",
        rememberLastMonth: "前回表示した月を記憶",
        groupLunarAndHolidays: "旧暦・二十四節気・法定休日",
        holidayRegionLabel: "祝日・休日の国/地域",
        showLunarCalendar: "旧暦を表示",
        showSolarTermsAndHolidays: "二十四節気と法定休日バッジを表示",
        statutoryDataLabel: "法定休日スケジュール（2015–2027 同梱）",
        syncingButton: "同期中…",
        syncOnlineButton: "オンライン更新",
        syncInProgressMsg: "holiday-cn から最新の休日データを取得中…",
        syncUpToDateMsg: "最新データです（2015–2027 同梱）。",
        groupAgendaList: "予定タイムライン",
        showAgendaListToggle: "予定リストを表示（オフでコンパクト表示）",
        agendaDaysSpan: "予定の表示日数",
        showWeekInSectionHeader: "日付見出しに週番号を表示",
        integrateRemindersToggle: "Apple リマインダーを統合表示",
        groupNewEventDefaults: "新規予定の初期値",
        defaultCalendarLabel: "デフォルトカレンダー",
        followSystemDefault: "システムのデフォルト",
        defaultDurationLabel: "デフォルト所要時間",
        groupSystemSync: "システム同期とカレンダー管理",
        calendarPermissionLabel: "カレンダー権限",
        reminderPermissionLabel: "リマインダー権限",
        subscribedCalendarsLabel: "表示するカレンダー（iCloud / Google / Exchange）",
        manageButton: "管理",
        permissionAuthorized: "許可済み",
        permissionRequest: "権限をリクエスト",
        permissionGoToSettings: "システム設定を開く",
        manageCalendarsSheetTitle: "表示するカレンダーとリストの管理",
        noCalendarsFoundHint: "カレンダーが見つかりません。先にシステム設定でアクセスを許可してください。",
        groupMenuBarDisplay: "メニューバー表示",
        menuBarModeLabel: "表示モード",
        modeIconAndClock: "アイコン + 時刻",
        modeIconOnly: "アイコンのみ",
        modeClockOnly: "時刻テキストのみ",
        iconStyleLabel: "日付アイコンのスタイル",
        iconStyleBox: "日付ボックス [30]",
        iconStyleHeader: "カレンダー枠 [30]",
        iconStyleWeekday: "曜日 + 日付 [30]",
        iconStyleMinimal: "ミニマル記号",
        showNextMeetingCountdown: "次の予定タイトルとカウントダウンを表示",
        groupStatusBarClock: "メニューバー時計と複数タイムゾーン",
        enableCustomFormat: "カスタム書式を使用（絵文字・複数タイムゾーン対応）",
        customFormatPlaceholder: "例: MM/dd EEE HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "プリセット:",
        presetStandard: "標準",
        presetSeconds: "秒あり",
        presetDualUTC: "UTC 併記",
        presetNewYork: "NY 併記",
        showDateToggle: "日付を表示",
        showWeekdayToggle: "曜日を表示",
        use24HourToggle: "24時間表示",
        showAMPMToggle: "午前 / 午後を表示",
        showSecondsToggle: "秒を表示",
        groupPanelHeaderClock: "パネル上部のデジタル時計",
        showPanelClockToggle: "パネル上部にリアルタイム時計を表示",
        secondaryTimeZoneLabel: "サブタイムゾーン（空欄で非表示、例: UTC）",
        secondaryTimeZonePlaceholder: "例: UTC",
        aboutBuildSubtitle: "Swift 6 ネイティブビルド (macOS 15+)",
        aboutPrivacyBullet: "100% ローカル動作・テレメトリなし：macOS EventKit で双方向同期",
        aboutAlmanacBullet: "旧暦・干支・Meeus 二十四節気および 2015–2027 休日バッジ内蔵",
        aboutMeetingBullet: "自然言語クイック入力 + Zoom / Teams / Meet / Feishu / WeMeet ワンクリック参加",
        aboutURLSchemeBullet: "URL スキーム連携: open toki://date/2026-12-31 または toki://today",
        aboutCreditsBullet: "MacCalendar および holiday-cn オープンソースプロジェクトに感謝",
        checkForUpdatesButton: "アップデートを確認",
        checkingForUpdatesButton: "確認中…",
        upToDateStatus: "最新バージョンです",
        downloadUpdateButton: "ダウンロード",
        repeatLabel: "繰り返し",
        endRepeatLabel: "繰り返し終了",
        openInMapsButton: "マップ",
        attendeesHeader: "参加者",
        unnamedParticipant: "参加者",
        organizerBadge: "主催者",
        youBadge: "自分",
        groupDesktopWidget: "デスクトップウィジェット",
        showDesktopWidgetToggle: "デスクトップにウィジェットを表示",
        widgetSizeLabel: "ウィジェットサイズ",
        widgetDescription: "カレンダー、旧暦・二十四節気、休日、直近の予定を一覧表示。",
        errCalendarDenied: "カレンダーへのアクセス権限がありません。「システム設定 → プライバシーとセキュリティ → カレンダー」で許可してください。",
        errReminderDenied: "リマインダーへのアクセス権限がありません。「システム設定 → プライバシーとセキュリティ → リマインダー」で許可してください。",
        errNoWritableCalendar: "書き込み可能なカレンダーが見つかりません。",
        errItemNotFound: "対象の予定またはリマインダーが見つかりません。",
        errEmptyTitle: "タイトルを入力してください。"
    )

    // MARK: - 5. Korean (ko)
    public static let ko = L10nStrings(
        followSystemLanguage: "시스템 기본값",
        languageLabel: "언어",
        todayShort: "오늘",
        backToToday: "오늘로 이동 (Space)",
        join: "참여",
        create: "생성",
        saveChanges: "변경사항 저장",
        cancel: "취소",
        done: "완료",
        edit: "편집…",
        delete: "삭제…",
        ongoing: "진행 중",
        allDay: "종일",
        reminderShort: "할 일",
        untitledEvent: "(제목 없는 일정)",
        untitledReminder: "(제목 없는 미리 알림)",
        weekColumnHeader: "주",
        offDayBadge: "휴",
        workDayBadge: "근",
        jumpYearMonthTooltip: "연/월 빠른 이동 (G)",
        pinnedTooltip: "데스크탑에 고정됨 — 클릭하여 해제 (P)",
        previousMonthTooltip: "이전 달 ([)",
        nextMonthTooltip: "다음 달 (])",
        quickCreateTooltip: "자연어 빠른 일정 생성 (N)",
        openFullEditorTooltip: "전체 편집 창 열기",
        newEventWindowMenu: "새 일정 창… (⌘N)",
        collapseQuickEntryMenu: "빠른 입력창 접기",
        expandQuickEntryMenu: "자연어 빠른 생성 (N)",
        hideAgendaListMenu: "일정 목록 숨기기 (캘린더만)",
        showAgendaListMenu: "일정 목록 표시",
        unpinFromDesktopMenu: "데스크탑 고정 해제 (P)",
        pinToDesktopMenu: "데스크탑에 고정 (P)",
        preferencesMenu: "설정… (⌘,)",
        quitTokiMenu: "Toki 종료",
        openCalendarPanelMenu: "Toki 캘린더 열기",
        closeCalendarPanelMenu: "캘린더 패널 닫기",
        createEventOnDayMenu: "이 날짜에 새 일정…",
        jumpButton: "이동",
        quickEntryPlaceholder: "예: tomorrow from 15 to 16 Review /work 또는 !todo",
        tokenTitle: "제목",
        tokenDate: "날짜",
        tokenTime: "시간",
        tokenDuration: "소요",
        tokenCalendar: "캘린더",
        openSettingsButton: "설정 열기",
        authorizeCalendarBanner: "일정 및 회의 동기화를 위해 캘린더 권한을 허용해 주세요",
        authorizeButton: "권한 허용",
        openPrivacySettingsButton: "개인정보 설정",
        quickAlertMenu: "빠른 알림",
        alertNone: "없음",
        alertAtTime: "일정 시작 시간",
        alert5m: "5분 전",
        alert15m: "15분 전",
        alert30m: "30분 전",
        alert1h: "1시간 전",
        alert1d: "1일 전",
        copySummaryMenu: "일정 요약 복사",
        recurringDeletePrompt: "반복 일정입니다. 삭제 범위를 선택하세요:",
        deleteThisOnly: "이 일정만",
        deleteAllFuture: "향후 모든 일정",
        newEventWindowTitle: "새 일정",
        editEventWindowTitle: "일정 편집",
        eventSegment: "일정",
        reminderSegment: "미리 알림",
        smartFillPlaceholder: "스마트 입력: Friday 14:00-15:30 Review /work",
        eventTitlePlaceholder: "일정 제목",
        reminderTitlePlaceholder: "미리 알림 제목",
        locationOrLinkPlaceholder: "장소 또는 화상회의 링크",
        startTimeLabel: "시작",
        dueTimeLabel: "기한",
        endTimeLabel: "종료",
        urlPlaceholder: "URL (회의 링크 등)",
        eventKitSyncHint: "변경사항은 macOS EventKit을 통해 자동 동기화됩니다",
        settingsWindowTitle: "Toki 설정",
        tabGeneral: "일반",
        tabCalendar: "캘린더",
        tabSchedule: "일정",
        tabMenuBar: "메뉴 막대",
        tabAbout: "정보",
        groupApplication: "애플리케이션",
        launchAtLogin: "로그인 시 자동 실행",
        groupShortcuts: "단축키",
        enableGlobalHotKey: "전역 단축키 사용",
        toggleTokiHotKey: "Toki 열기 / 닫기",
        recordShortcutPrompt: "단축키 입력 (Esc 취소)…",
        keyboardNavigationTitle: "패널 키보드 탐색",
        keyboardNavigationDesc: "Space 오늘 · ←/→ ±1일 · ↑/↓ ±1주 · [/] ±1개월 · N 빠른 생성 · G 연월 이동 · P 고정 · J 회의 참여",
        groupAppearance: "화면 모드",
        themeMode: "테마",
        themeLight: "라이트",
        themeDark: "다크",
        themeSystem: "시스템",
        windowTranslucent: "반투명 블러 효과",
        backgroundMaterial: "배경 재질",
        materialOpaque: "불투명",
        groupCalendarView: "캘린더 보기",
        weekStartsOn: "주 시작 요일",
        sunday: "일요일",
        monday: "월요일",
        saturday: "토요일",
        weekdaySymbolStyleLabel: "요일 표시 스타일",
        weekdayStyleShort: "표준 (요일)",
        weekdayStyleVeryShort: "짧게 (1글자)",
        weekdayStyleEnglish: "영어 (Sun / Mon)",
        showEventDots: "일정 색상 점 표시",
        showWeekNumbersColumn: "왼쪽에 주차 열 표시",
        rememberLastMonth: "마지막으로 본 월 기억",
        groupLunarAndHolidays: "음력 및 법정 휴일",
        holidayRegionLabel: "공휴일 국가/지역",
        showLunarCalendar: "음력 날짜 표시",
        showSolarTermsAndHolidays: "24절기 및 휴일/대체근무 배지 표시",
        statutoryDataLabel: "법정 휴일 데이터 (2015–2027 내장)",
        syncingButton: "동기화 중…",
        syncOnlineButton: "온라인 업데이트",
        syncInProgressMsg: "holiday-cn에서 최신 휴일 데이터를 동기화하는 중…",
        syncUpToDateMsg: "최신 데이터입니다 (2015–2027 내장).",
        groupAgendaList: "일정 목록",
        showAgendaListToggle: "일정 목록 표시 (끄면 컴팩트 달력)",
        agendaDaysSpan: "일정 표시 기간",
        showWeekInSectionHeader: "날짜 헤더에 주차 표시",
        integrateRemindersToggle: "Apple 미리 알림 함께 표시",
        groupNewEventDefaults: "새 일정 기본값",
        defaultCalendarLabel: "기본 캘린더",
        followSystemDefault: "시스템 기본값",
        defaultDurationLabel: "기본 소요 시간",
        groupSystemSync: "시스템 동기화 및 캘린더 관리",
        calendarPermissionLabel: "캘린더 접근 권한",
        reminderPermissionLabel: "미리 알림 접근 권한",
        subscribedCalendarsLabel: "표시할 캘린더 (iCloud / Google / Exchange)",
        manageButton: "관리",
        permissionAuthorized: "허용됨",
        permissionRequest: "권한 요청",
        permissionGoToSettings: "시스템 설정 열기",
        manageCalendarsSheetTitle: "표시할 캘린더 및 목록 관리",
        noCalendarsFoundHint: "캘린더가 없습니다. 먼저 캘린더 또는 미리 알림 권한을 허용해 주세요.",
        groupMenuBarDisplay: "메뉴 막대 표시",
        menuBarModeLabel: "표시 모드",
        modeIconAndClock: "아이콘 + 시계",
        modeIconOnly: "아이콘만",
        modeClockOnly: "시간 텍스트만",
        iconStyleLabel: "동적 날짜 아이콘 스타일",
        iconStyleBox: "숫자 박스 [30]",
        iconStyleHeader: "달력 상단바 [30]",
        iconStyleWeekday: "요일 + 날짜 [30]",
        iconStyleMinimal: "미니멀 심볼",
        showNextMeetingCountdown: "다음 일정 제목 및 남은 시간 표시",
        groupStatusBarClock: "메뉴 막대 시계 및 다중 시간대",
        enableCustomFormat: "사용자 지정 형식 사용 (이모지 및 다중 시간대)",
        customFormatPlaceholder: "예: MMM d EEE HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "프리셋:",
        presetStandard: "표준",
        presetSeconds: "초 포함",
        presetDualUTC: "UTC 병기",
        presetNewYork: "뉴욕 병기",
        showDateToggle: "날짜 표시",
        showWeekdayToggle: "요일 표시",
        use24HourToggle: "24시간제 사용",
        showAMPMToggle: "오전 / 오후 표시",
        showSecondsToggle: "초 표시",
        groupPanelHeaderClock: "패널 상단 시계 바",
        showPanelClockToggle: "패널 상단에 실시간 시계 표시",
        secondaryTimeZoneLabel: "보조 시간대 (예: UTC / Asia/Tokyo)",
        secondaryTimeZonePlaceholder: "예: UTC",
        aboutBuildSubtitle: "Swift 6 네이티브 빌드 (macOS 15+)",
        aboutPrivacyBullet: "100% 로컬 동작 · 추적 없음 — macOS EventKit 양방향 동기화",
        aboutAlmanacBullet: "음력, 간지·띠, Meeus 24절기 및 2015–2027 휴일 배지 내장",
        aboutMeetingBullet: "자연어 빠른 입력 + Zoom / Teams / Meet / Feishu 원클릭 회의 참여",
        aboutURLSchemeBullet: "URL 자동화: open toki://date/2026-12-31 또는 toki://today",
        aboutCreditsBullet: "MacCalendar 및 holiday-cn 오픈소스 프로젝트에 감사드립니다",
        checkForUpdatesButton: "업데이트 확인",
        checkingForUpdatesButton: "확인 중…",
        upToDateStatus: "최신 버전입니다",
        downloadUpdateButton: "다운로드",
        repeatLabel: "반복",
        endRepeatLabel: "반복 종료",
        openInMapsButton: "지도",
        attendeesHeader: "참석자",
        unnamedParticipant: "참석자",
        organizerBadge: "주최자",
        youBadge: "나",
        groupDesktopWidget: "데스크탑 위젯",
        showDesktopWidgetToggle: "데스크탑에 위젯 고정 표시",
        widgetSizeLabel: "위젯 크기",
        widgetDescription: "달력, 음력·24절기, 공휴일 및 다가오는 일정을 한눈에 확인합니다.",
        errCalendarDenied: "캘린더 권한이 없습니다. 시스템 설정 → 개인정보 보호 및 보안 → 캘린더에서 허용해 주세요.",
        errReminderDenied: "미리 알림 권한이 없습니다. 시스템 설정 → 개인정보 보호 및 보안 → 미리 알림에서 허용해 주세요.",
        errNoWritableCalendar: "쓰기 가능한 캘린더를 찾을 수 없습니다.",
        errItemNotFound: "해당 일정 또는 미리 알림을 찾을 수 없습니다.",
        errEmptyTitle: "제목을 입력해 주세요."
    )

    // MARK: - 6. German (de)
    public static let de = L10nStrings(
        followSystemLanguage: "Systemstandard",
        languageLabel: "Sprache",
        todayShort: "Heute",
        backToToday: "Zu Heute springen (Space)",
        join: "Beitreten",
        create: "Erstellen",
        saveChanges: "Speichern",
        cancel: "Abbrechen",
        done: "Fertig",
        edit: "Bearbeiten…",
        delete: "Löschen…",
        ongoing: "LÄUFT",
        allDay: "Ganztägig",
        reminderShort: "Aufgabe",
        untitledEvent: "(Unbenannter Termin)",
        untitledReminder: "(Unbenannte Erinnerung)",
        weekColumnHeader: "KW",
        offDayBadge: "OFF",
        workDayBadge: "WRK",
        jumpYearMonthTooltip: "Zu Jahr / Monat springen (G)",
        pinnedTooltip: "Angeheftet — zum Lösen klicken (P)",
        previousMonthTooltip: "Vorheriger Monat ([)",
        nextMonthTooltip: "Nächster Monat (])",
        quickCreateTooltip: "Schnelleingabe in natürlicher Sprache (N)",
        openFullEditorTooltip: "Vollständigen Editor öffnen",
        newEventWindowMenu: "Neues Terminfenster… (⌘N)",
        collapseQuickEntryMenu: "Schnelleingabe ausblenden",
        expandQuickEntryMenu: "Schnelleingabe öffnen (N)",
        hideAgendaListMenu: "Terminliste ausblenden",
        showAgendaListMenu: "Terminliste einblenden",
        unpinFromDesktopMenu: "Vom Schreibtisch lösen (P)",
        pinToDesktopMenu: "Am Schreibtisch anheften (P)",
        preferencesMenu: "Einstellungen… (⌘,)",
        quitTokiMenu: "Toki beenden",
        openCalendarPanelMenu: "Toki Kalender öffnen",
        closeCalendarPanelMenu: "Kalender schließen",
        createEventOnDayMenu: "Neuer Termin an diesem Tag…",
        jumpButton: "Los",
        quickEntryPlaceholder: "z. B. Review tomorrow from 15 to 16 /work oder !todo",
        tokenTitle: "Titel",
        tokenDate: "Datum",
        tokenTime: "Zeit",
        tokenDuration: "Dauer",
        tokenCalendar: "Kalender",
        openSettingsButton: "Einstellungen",
        authorizeCalendarBanner: "Kalenderzugriff erlauben, um Termine zu synchronisieren",
        authorizeButton: "Erlauben",
        openPrivacySettingsButton: "Datenschutz",
        quickAlertMenu: "Erinnerung",
        alertNone: "Keine",
        alertAtTime: "Zum Terminzeitpunkt",
        alert5m: "5 Minuten vorher",
        alert15m: "15 Minuten vorher",
        alert30m: "30 Minuten vorher",
        alert1h: "1 Stunde vorher",
        alert1d: "1 Tag vorher",
        copySummaryMenu: "Zusammenfassung kopieren",
        recurringDeletePrompt: "Serientermin löschen:",
        deleteThisOnly: "Nur diesen Termin",
        deleteAllFuture: "Alle zukünftigen Termine",
        newEventWindowTitle: "Neuer Termin",
        editEventWindowTitle: "Termin bearbeiten",
        eventSegment: "Termin",
        reminderSegment: "Erinnerung",
        smartFillPlaceholder: "Schnelleingabe: Friday 14:00-15:30 Review /work",
        eventTitlePlaceholder: "Termintitel",
        reminderTitlePlaceholder: "Erinnerungstitel",
        locationOrLinkPlaceholder: "Ort oder Meeting-Link",
        startTimeLabel: "Beginn",
        dueTimeLabel: "Fällig",
        endTimeLabel: "Ende",
        urlPlaceholder: "URL (z. B. Meeting-Link)",
        eventKitSyncHint: "Änderungen werden automatisch über macOS EventKit synchronisiert",
        settingsWindowTitle: "Toki Einstellungen",
        tabGeneral: "Allgemein",
        tabCalendar: "Kalender",
        tabSchedule: "Termine",
        tabMenuBar: "Menüleiste",
        tabAbout: "Über",
        groupApplication: "Programm",
        launchAtLogin: "Bei Anmeldung starten",
        groupShortcuts: "Kurzbefehle",
        enableGlobalHotKey: "Globalen Kurzbefehl aktivieren",
        toggleTokiHotKey: "Toki ein- / ausblenden",
        recordShortcutPrompt: "Tastenkombination drücken (Esc)…",
        keyboardNavigationTitle: "Tastaturnavigation im Panel",
        keyboardNavigationDesc: "Space Heute · ←/→ ±1 Tag · ↑/↓ ±1 Woche · [/] ±1 Monat · N Schnelleingabe · G Sprung · P Anheften · J Meeting",
        groupAppearance: "Erscheinungsbild",
        themeMode: "Modus",
        themeLight: "Hell",
        themeDark: "Dunkel",
        themeSystem: "System",
        windowTranslucent: "Transparenter Hintergrund",
        backgroundMaterial: "Hintergrundmaterial",
        materialOpaque: "Deckend",
        groupCalendarView: "Kalenderansicht",
        weekStartsOn: "Wochenbeginn",
        sunday: "Sonntag",
        monday: "Montag",
        saturday: "Samstag",
        weekdaySymbolStyleLabel: "Wochentagsstil",
        weekdayStyleShort: "Kurz (Lokalisiert)",
        weekdayStyleVeryShort: "Kompakt (1 Zeichen)",
        weekdayStyleEnglish: "Englisch (Sun / Mon)",
        showEventDots: "Farbige Terminpunkte anzeigen",
        showWeekNumbersColumn: "Kalenderwochen-Spalte anzeigen",
        rememberLastMonth: "Zuletzt geöffneten Monat merken",
        groupLunarAndHolidays: "Mondkalender & Feiertage",
        holidayRegionLabel: "Feiertagsregion",
        showLunarCalendar: "Chinesischen Mondkalender anzeigen",
        showSolarTermsAndHolidays: "24 Sonnenbegriffe & Feiertags-Badges anzeigen",
        statutoryDataLabel: "Feiertagsdaten (2015–2027 integriert)",
        syncingButton: "Lädt…",
        syncOnlineButton: "Online aktualisieren",
        syncInProgressMsg: "Aktualisiere Feiertagsdaten von holiday-cn…",
        syncUpToDateMsg: "Feiertagsdaten sind aktuell (2015–2027 integriert).",
        groupAgendaList: "Terminliste",
        showAgendaListToggle: "Terminliste anzeigen",
        agendaDaysSpan: "Vorschauzeitraum",
        showWeekInSectionHeader: "Kalenderwoche in Tagesüberschrift",
        integrateRemindersToggle: "Apple Erinnerungen einbeziehen",
        groupNewEventDefaults: "Standardwerte für neue Termine",
        defaultCalendarLabel: "Standardkalender",
        followSystemDefault: "Systemstandard",
        defaultDurationLabel: "Standarddauer",
        groupSystemSync: "System-Sync & Kalenderverwaltung",
        calendarPermissionLabel: "Kalenderzugriff",
        reminderPermissionLabel: "Erinnerungszugriff",
        subscribedCalendarsLabel: "Sichtbare Kalender (iCloud / Google / Exchange)",
        manageButton: "Verwalten",
        permissionAuthorized: "Autorisiert",
        permissionRequest: "Zugriff anfordern",
        permissionGoToSettings: "Systemeinstellungen",
        manageCalendarsSheetTitle: "Sichtbare Kalender & Listen",
        noCalendarsFoundHint: "Keine Kalender gefunden. Bitte zuerst den Zugriff in den Systemeinstellungen erlauben.",
        groupMenuBarDisplay: "Menüleisten-Darstellung",
        menuBarModeLabel: "Anzeigemodus",
        modeIconAndClock: "Symbol + Uhrzeit",
        modeIconOnly: "Nur Symbol",
        modeClockOnly: "Nur Uhrzeit",
        iconStyleLabel: "Datumssymbol-Stil",
        iconStyleBox: "Datumsrahmen [30]",
        iconStyleHeader: "Kalenderblatt [30]",
        iconStyleWeekday: "Wochentag + Tag [30]",
        iconStyleMinimal: "Minimales Symbol",
        showNextMeetingCountdown: "Nächsten Termin & Countdown anzeigen",
        groupStatusBarClock: "Menüleisten-Uhr & Zeitzonen",
        enableCustomFormat: "Eigenes Format (Emoji & Multi-Zeitzone)",
        customFormatPlaceholder: "z. B. EEE d. MMM HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "Vorlagen:",
        presetStandard: "Standard",
        presetSeconds: "Mit Sekunden",
        presetDualUTC: "Dual UTC",
        presetNewYork: "New York",
        showDateToggle: "Datum anzeigen",
        showWeekdayToggle: "Wochentag anzeigen",
        use24HourToggle: "24-Stunden-Format",
        showAMPMToggle: "AM / PM anzeigen",
        showSecondsToggle: "Sekunden anzeigen",
        groupPanelHeaderClock: "Kopfleisten-Uhr im Panel",
        showPanelClockToggle: "Große Digitaluhr im Panel anzeigen",
        secondaryTimeZoneLabel: "Zweite Zeitzone (z. B. UTC / Asia/Tokyo)",
        secondaryTimeZonePlaceholder: "z. B. UTC",
        aboutBuildSubtitle: "Nativer Swift 6 Build (macOS 15+)",
        aboutPrivacyBullet: "100 % lokal ohne Telemetrie — Zwei-Wege-Sync über macOS EventKit",
        aboutAlmanacBullet: "Mondkalender, Meeus 24 Sonnenbegriffe & 2015–2027 Feiertags-Badges",
        aboutMeetingBullet: "Schnelleingabe + 1-Klick-Beitritt für Zoom, Teams, Meet, Lark & Tencent",
        aboutURLSchemeBullet: "URL-Automation: open toki://date/2026-12-31 oder toki://today",
        aboutCreditsBullet: "Dank an die Open-Source-Projekte MacCalendar und holiday-cn",
        checkForUpdatesButton: "Nach Updates suchen",
        checkingForUpdatesButton: "Prüfe…",
        upToDateStatus: "Toki ist auf dem neuesten Stand",
        downloadUpdateButton: "Herunterladen",
        repeatLabel: "Wiederholen",
        endRepeatLabel: "Ende",
        openInMapsButton: "Karten",
        attendeesHeader: "Teilnehmer",
        unnamedParticipant: "Teilnehmer",
        organizerBadge: "Organisator",
        youBadge: "Ich",
        groupDesktopWidget: "Schreibtisch-Widget",
        showDesktopWidgetToggle: "Widget auf dem Schreibtisch anzeigen",
        widgetSizeLabel: "Widget-Größe",
        widgetDescription: "Kalender, Mondalmanach, Feiertage und anstehende Termine.",
        errCalendarDenied: "Kein Kalenderzugriff. Bitte unter Systemeinstellungen → Datenschutz & Sicherheit → Kalender aktivieren.",
        errReminderDenied: "Kein Erinnerungszugriff. Bitte unter Systemeinstellungen → Datenschutz & Sicherheit → Erinnerungen aktivieren.",
        errNoWritableCalendar: "Kein beschreibbarer Kalender gefunden.",
        errItemNotFound: "Termin oder Erinnerung wurde nicht gefunden.",
        errEmptyTitle: "Der Titel darf nicht leer sein."
    )

    // MARK: - 7. French (fr)
    public static let fr = L10nStrings(
        followSystemLanguage: "Langue du système",
        languageLabel: "Langue",
        todayShort: "Auj.",
        backToToday: "Revenir à aujourd’hui (Space)",
        join: "Rejoindre",
        create: "Créer",
        saveChanges: "Enregistrer",
        cancel: "Annuler",
        done: "Terminé",
        edit: "Modifier…",
        delete: "Supprimer…",
        ongoing: "EN COURS",
        allDay: "Journée",
        reminderShort: "Tâche",
        untitledEvent: "(Événement sans titre)",
        untitledReminder: "(Rappel sans titre)",
        weekColumnHeader: "Sem",
        offDayBadge: "OFF",
        workDayBadge: "WRK",
        jumpYearMonthTooltip: "Aller à l’année / au mois (G)",
        pinnedTooltip: "Épinglé au bureau — cliquer pour détacher (P)",
        previousMonthTooltip: "Mois précédent ([)",
        nextMonthTooltip: "Mois suivant (])",
        quickCreateTooltip: "Saisie rapide en langage naturel (N)",
        openFullEditorTooltip: "Ouvrir l’éditeur complet",
        newEventWindowMenu: "Nouvel événement… (⌘N)",
        collapseQuickEntryMenu: "Masquer la saisie rapide",
        expandQuickEntryMenu: "Saisie rapide (N)",
        hideAgendaListMenu: "Masquer la liste d’agenda",
        showAgendaListMenu: "Afficher la liste d’agenda",
        unpinFromDesktopMenu: "Détacher du bureau (P)",
        pinToDesktopMenu: "Épingler au bureau (P)",
        preferencesMenu: "Réglages… (⌘,)",
        quitTokiMenu: "Quitter Toki",
        openCalendarPanelMenu: "Ouvrir le calendrier Toki",
        closeCalendarPanelMenu: "Fermer le calendrier",
        createEventOnDayMenu: "Nouvel événement ce jour…",
        jumpButton: "Aller",
        quickEntryPlaceholder: "ex. Review tomorrow from 15 to 16 /work ou !todo",
        tokenTitle: "Titre",
        tokenDate: "Date",
        tokenTime: "Heure",
        tokenDuration: "Durée",
        tokenCalendar: "Calendrier",
        openSettingsButton: "Réglages",
        authorizeCalendarBanner: "Autorisez l’accès au Calendrier pour synchroniser vos événements",
        authorizeButton: "Autoriser",
        openPrivacySettingsButton: "Confidentialité",
        quickAlertMenu: "Rappel rapide",
        alertNone: "Aucun",
        alertAtTime: "À l’heure de l’événement",
        alert5m: "5 minutes avant",
        alert15m: "15 minutes avant",
        alert30m: "30 minutes avant",
        alert1h: "1 heure avant",
        alert1d: "1 jour avant",
        copySummaryMenu: "Copier le résumé",
        recurringDeletePrompt: "Cet événement est récurrent. Supprimer :",
        deleteThisOnly: "Cet événement uniquement",
        deleteAllFuture: "Tous les événements futurs",
        newEventWindowTitle: "Nouvel événement",
        editEventWindowTitle: "Modifier l’événement",
        eventSegment: "Événement",
        reminderSegment: "Rappel",
        smartFillPlaceholder: "Saisie intelligente : Friday 14:00-15:30 Review /work",
        eventTitlePlaceholder: "Titre de l’événement",
        reminderTitlePlaceholder: "Titre du rappel",
        locationOrLinkPlaceholder: "Lieu ou lien de visioconférence",
        startTimeLabel: "Début",
        dueTimeLabel: "Échéance",
        endTimeLabel: "Fin",
        urlPlaceholder: "URL (lien de réunion)",
        eventKitSyncHint: "Synchronisation automatique via macOS EventKit",
        settingsWindowTitle: "Réglages Toki",
        tabGeneral: "Général",
        tabCalendar: "Calendrier",
        tabSchedule: "Agenda",
        tabMenuBar: "Barre des menus",
        tabAbout: "À propos",
        groupApplication: "Application",
        launchAtLogin: "Ouvrir à la connexion",
        groupShortcuts: "Raccourcis clavier",
        enableGlobalHotKey: "Activer le raccourci global",
        toggleTokiHotKey: "Afficher / masquer Toki",
        recordShortcutPrompt: "Appuyez sur les touches (Échap)…",
        keyboardNavigationTitle: "Navigation clavier dans le panneau",
        keyboardNavigationDesc: "Space Aujourd’hui · ←/→ ±1 j · ↑/↓ ±1 sem · [/] ±1 mois · N Saisie rapide · G Aller · P Épingler · J Réunion",
        groupAppearance: "Apparence",
        themeMode: "Thème",
        themeLight: "Clair",
        themeDark: "Sombre",
        themeSystem: "Système",
        windowTranslucent: "Transparence floutée",
        backgroundMaterial: "Matériau d’arrière-plan",
        materialOpaque: "Opaque",
        groupCalendarView: "Grille du calendrier",
        weekStartsOn: "Premier jour de la semaine",
        sunday: "Dimanche",
        monday: "Lundi",
        saturday: "Samedi",
        weekdaySymbolStyleLabel: "Style des jours",
        weekdayStyleShort: "Court (Localisé)",
        weekdayStyleVeryShort: "Compact (1 car.)",
        weekdayStyleEnglish: "Anglais (Sun / Mon)",
        showEventDots: "Afficher les points colorés d’événements",
        showWeekNumbersColumn: "Afficher la colonne des numéros de semaine",
        rememberLastMonth: "Mémoriser le dernier mois consulté",
        groupLunarAndHolidays: "Calendrier lunaire & jours fériés",
        holidayRegionLabel: "Région des jours fériés",
        showLunarCalendar: "Afficher le calendrier lunaire chinois",
        showSolarTermsAndHolidays: "Afficher les 24 termes solaires et badges fériés",
        statutoryDataLabel: "Jours fériés officiels (2015–2027 inclus)",
        syncingButton: "Sync…",
        syncOnlineButton: "Mettre à jour",
        syncInProgressMsg: "Synchronisation des jours fériés depuis holiday-cn…",
        syncUpToDateMsg: "Les données sont à jour (2015–2027 inclus).",
        groupAgendaList: "Liste d’agenda",
        showAgendaListToggle: "Afficher la liste d’agenda",
        agendaDaysSpan: "Nombre de jours affichés",
        showWeekInSectionHeader: "Afficher le numéro de semaine dans les en-têtes",
        integrateRemindersToggle: "Intégrer les Rappels Apple",
        groupNewEventDefaults: "Valeurs par défaut",
        defaultCalendarLabel: "Calendrier par défaut",
        followSystemDefault: "Par défaut du système",
        defaultDurationLabel: "Durée par défaut",
        groupSystemSync: "Synchronisation système & calendriers",
        calendarPermissionLabel: "Accès Calendrier",
        reminderPermissionLabel: "Accès Rappels",
        subscribedCalendarsLabel: "Calendriers visibles (iCloud / Google / Exchange)",
        manageButton: "Gérer",
        permissionAuthorized: "Autorisé",
        permissionRequest: "Autoriser",
        permissionGoToSettings: "Réglages Système",
        manageCalendarsSheetTitle: "Calendriers et listes visibles",
        noCalendarsFoundHint: "Aucun calendrier trouvé. Veuillez d’abord autoriser l’accès.",
        groupMenuBarDisplay: "Barre des menus",
        menuBarModeLabel: "Mode d’affichage",
        modeIconAndClock: "Icône + Horloge",
        modeIconOnly: "Icône seule",
        modeClockOnly: "Horloge seule",
        iconStyleLabel: "Style d’icône dynamique",
        iconStyleBox: "Cadre date [30]",
        iconStyleHeader: "Calendrier [30]",
        iconStyleWeekday: "Jour + Date [30]",
        iconStyleMinimal: "Symbole minimal",
        showNextMeetingCountdown: "Afficher le prochain événement et compte à rebours",
        groupStatusBarClock: "Horloge & fuseaux horaires",
        enableCustomFormat: "Format personnalisé (Emoji & multi-fuseaux)",
        customFormatPlaceholder: "ex. EEE d MMM HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "Modèles :",
        presetStandard: "Standard",
        presetSeconds: "Avec secondes",
        presetDualUTC: "Double UTC",
        presetNewYork: "New York",
        showDateToggle: "Afficher la date",
        showWeekdayToggle: "Afficher le jour",
        use24HourToggle: "Format 24 heures",
        showAMPMToggle: "Afficher AM / PM",
        showSecondsToggle: "Afficher les secondes",
        groupPanelHeaderClock: "Horloge en haut du panneau",
        showPanelClockToggle: "Afficher l’horloge numérique en haut du panneau",
        secondaryTimeZoneLabel: "Fuseau secondaire (ex. UTC / Asia/Tokyo)",
        secondaryTimeZonePlaceholder: "ex. UTC",
        aboutBuildSubtitle: "Build natif Swift 6 (macOS 15+)",
        aboutPrivacyBullet: "100 % local sans télémétrie — synchronisation via macOS EventKit",
        aboutAlmanacBullet: "Calendrier lunaire, 24 termes solaires Meeus & jours fériés 2015–2027",
        aboutMeetingBullet: "Saisie rapide + accès en 1 clic à Zoom, Teams, Meet, Lark & Tencent",
        aboutURLSchemeBullet: "Automatisation URL : open toki://date/2026-12-31 ou toki://today",
        aboutCreditsBullet: "Remerciements aux projets open source MacCalendar et holiday-cn",
        checkForUpdatesButton: "Rechercher des mises à jour",
        checkingForUpdatesButton: "Vérification…",
        upToDateStatus: "Vous utilisez la dernière version",
        downloadUpdateButton: "Télécharger",
        repeatLabel: "Récurrence",
        endRepeatLabel: "Fin de récurrence",
        openInMapsButton: "Plans",
        attendeesHeader: "Participants",
        unnamedParticipant: "Participant",
        organizerBadge: "Organisateur",
        youBadge: "Moi",
        groupDesktopWidget: "Widget sur le bureau",
        showDesktopWidgetToggle: "Afficher le widget sur le bureau",
        widgetSizeLabel: "Taille du widget",
        widgetDescription: "Calendrier, almanach lunaire, jours fériés et prochains événements.",
        errCalendarDenied: "Accès au Calendrier refusé. Activez-le dans Réglages Système → Confidentialité et sécurité → Calendriers.",
        errReminderDenied: "Accès aux Rappels refusé. Activez-le dans Réglages Système → Confidentialité et sécurité → Rappels.",
        errNoWritableCalendar: "Aucun calendrier modifiable trouvé.",
        errItemNotFound: "Événement ou rappel introuvable.",
        errEmptyTitle: "Le titre ne peut pas être vide."
    )

    // MARK: - 7b. Spanish (es)
    public static let es = L10nStrings(
        followSystemLanguage: "Idioma del sistema",
        languageLabel: "Idioma",
        todayShort: "Hoy",
        backToToday: "Volver a hoy (Space)",
        join: "Unirse",
        create: "Crear",
        saveChanges: "Guardar",
        cancel: "Cancelar",
        done: "Listo",
        edit: "Editar…",
        delete: "Eliminar…",
        ongoing: "EN CURSO",
        allDay: "Todo el día",
        reminderShort: "Tarea",
        untitledEvent: "(Evento sin título)",
        untitledReminder: "(Recordatorio sin título)",
        weekColumnHeader: "Sem",
        offDayBadge: "OFF",
        workDayBadge: "WRK",
        jumpYearMonthTooltip: "Ir a año / mes (G)",
        pinnedTooltip: "Fijado en el escritorio — clic para soltar (P)",
        previousMonthTooltip: "Mes anterior ([)",
        nextMonthTooltip: "Mes siguiente (])",
        quickCreateTooltip: "Entrada rápida en lenguaje natural (N)",
        openFullEditorTooltip: "Abrir editor completo",
        newEventWindowMenu: "Nueva ventana de evento… (⌘N)",
        collapseQuickEntryMenu: "Ocultar entrada rápida",
        expandQuickEntryMenu: "Entrada rápida (N)",
        hideAgendaListMenu: "Ocultar lista de agenda",
        showAgendaListMenu: "Mostrar lista de agenda",
        unpinFromDesktopMenu: "Soltar del escritorio (P)",
        pinToDesktopMenu: "Fijar en el escritorio (P)",
        preferencesMenu: "Ajustes… (⌘,)",
        quitTokiMenu: "Salir de Toki",
        openCalendarPanelMenu: "Abrir calendario Toki",
        closeCalendarPanelMenu: "Cerrar calendario",
        createEventOnDayMenu: "Nuevo evento en este día…",
        jumpButton: "Ir",
        quickEntryPlaceholder: "ej. Review tomorrow from 15 to 16 /work o !todo",
        tokenTitle: "Título",
        tokenDate: "Fecha",
        tokenTime: "Hora",
        tokenDuration: "Duración",
        tokenCalendar: "Calendario",
        openSettingsButton: "Ajustes",
        authorizeCalendarBanner: "Permite acceso al Calendario para sincronizar eventos",
        authorizeButton: "Permitir",
        openPrivacySettingsButton: "Privacidad",
        quickAlertMenu: "Alerta rápida",
        alertNone: "Ninguna",
        alertAtTime: "A la hora del evento",
        alert5m: "5 minutos antes",
        alert15m: "15 minutos antes",
        alert30m: "30 minutos antes",
        alert1h: "1 hora antes",
        alert1d: "1 día antes",
        copySummaryMenu: "Copiar resumen",
        recurringDeletePrompt: "Evento periódico. Elige qué eliminar:",
        deleteThisOnly: "Solo este evento",
        deleteAllFuture: "Todos los eventos futuros",
        newEventWindowTitle: "Nuevo evento",
        editEventWindowTitle: "Editar evento",
        eventSegment: "Evento",
        reminderSegment: "Recordatorio",
        smartFillPlaceholder: "Entrada inteligente: Friday 14:00-15:30 Review /work",
        eventTitlePlaceholder: "Título del evento",
        reminderTitlePlaceholder: "Título del recordatorio",
        locationOrLinkPlaceholder: "Ubicación o enlace de reunión",
        startTimeLabel: "Inicio",
        dueTimeLabel: "Vence",
        endTimeLabel: "Fin",
        urlPlaceholder: "URL (enlace de videollamada)",
        eventKitSyncHint: "Sincronización automática mediante macOS EventKit",
        settingsWindowTitle: "Ajustes de Toki",
        tabGeneral: "General",
        tabCalendar: "Calendario",
        tabSchedule: "Agenda",
        tabMenuBar: "Barra de menús",
        tabAbout: "Acerca de",
        groupApplication: "Aplicación",
        launchAtLogin: "Abrir al iniciar sesión",
        groupShortcuts: "Atajos de teclado",
        enableGlobalHotKey: "Activar atajo global",
        toggleTokiHotKey: "Mostrar / ocultar Toki",
        recordShortcutPrompt: "Pulsa combinación (Esc cancela)…",
        keyboardNavigationTitle: "Navegación con teclado",
        keyboardNavigationDesc: "Space Hoy · ←/→ ±1 día · ↑/↓ ±1 sem · [/] ±1 mes · N Entrada rápida · G Ir · P Fijar · J Reunión",
        groupAppearance: "Apariencia",
        themeMode: "Tema",
        themeLight: "Claro",
        themeDark: "Oscuro",
        themeSystem: "Sistema",
        windowTranslucent: "Transparencia translúcida",
        backgroundMaterial: "Material de fondo",
        materialOpaque: "Opaco",
        groupCalendarView: "Cuadrícula del calendario",
        weekStartsOn: "Primer día de la semana",
        sunday: "Domingo",
        monday: "Lunes",
        saturday: "Sábado",
        weekdaySymbolStyleLabel: "Estilo de días",
        weekdayStyleShort: "Corto (Localizado)",
        weekdayStyleVeryShort: "Compacto (1 letra)",
        weekdayStyleEnglish: "Inglés (Sun / Mon)",
        showEventDots: "Mostrar puntos de colores de eventos",
        showWeekNumbersColumn: "Mostrar columna de número de semana",
        rememberLastMonth: "Recordar el último mes abierto",
        groupLunarAndHolidays: "Calendario lunar y festivos",
        holidayRegionLabel: "Región de días festivos",
        showLunarCalendar: "Mostrar calendario lunar chino",
        showSolarTermsAndHolidays: "Mostrar 24 términos solares y festivos",
        statutoryDataLabel: "Festivos oficiales (2015–2027 incluidos)",
        syncingButton: "Sincronizando…",
        syncOnlineButton: "Actualizar online",
        syncInProgressMsg: "Sincronizando festivos desde holiday-cn…",
        syncUpToDateMsg: "Datos actualizados (2015–2027 incluidos).",
        groupAgendaList: "Lista de agenda",
        showAgendaListToggle: "Mostrar lista de agenda",
        agendaDaysSpan: "Días mostrados",
        showWeekInSectionHeader: "Mostrar semana en encabezados diarios",
        integrateRemindersToggle: "Incluir Recordatorios de Apple",
        groupNewEventDefaults: "Valores por defecto",
        defaultCalendarLabel: "Calendario por defecto",
        followSystemDefault: "Por defecto del sistema",
        defaultDurationLabel: "Duración por defecto",
        groupSystemSync: "Sincronización del sistema",
        calendarPermissionLabel: "Acceso a Calendario",
        reminderPermissionLabel: "Acceso a Recordatorios",
        subscribedCalendarsLabel: "Calendarios visibles (iCloud / Google / Exchange)",
        manageButton: "Gestionar",
        permissionAuthorized: "Autorizado",
        permissionRequest: "Permitir",
        permissionGoToSettings: "Ajustes del Sistema",
        manageCalendarsSheetTitle: "Calendarios y listas visibles",
        noCalendarsFoundHint: "No se encontraron calendarios. Concede acceso primero.",
        groupMenuBarDisplay: "Barra de menús",
        menuBarModeLabel: "Modo de visualización",
        modeIconAndClock: "Icono + Reloj",
        modeIconOnly: "Solo icono",
        modeClockOnly: "Solo reloj",
        iconStyleLabel: "Estilo de icono dinámico",
        iconStyleBox: "Recuadro [30]",
        iconStyleHeader: "Hoja calendario [30]",
        iconStyleWeekday: "Día + Fecha [30]",
        iconStyleMinimal: "Símbolo minimalista",
        showNextMeetingCountdown: "Mostrar próximo evento y cuenta atrás",
        groupStatusBarClock: "Reloj y zonas horarias",
        enableCustomFormat: "Formato personalizado (Emoji y multizona)",
        customFormatPlaceholder: "ej. EEE d MMM HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "Plantillas:",
        presetStandard: "Estándar",
        presetSeconds: "Con segundos",
        presetDualUTC: "Doble UTC",
        presetNewYork: "Nueva York",
        showDateToggle: "Mostrar fecha",
        showWeekdayToggle: "Mostrar día",
        use24HourToggle: "Formato de 24 horas",
        showAMPMToggle: "Mostrar AM / PM",
        showSecondsToggle: "Mostrar segundos",
        groupPanelHeaderClock: "Reloj superior del panel",
        showPanelClockToggle: "Mostrar reloj digital en la cabecera",
        secondaryTimeZoneLabel: "Zona secundaria (ej. UTC / Asia/Tokyo)",
        secondaryTimeZonePlaceholder: "ej. UTC",
        aboutBuildSubtitle: "Compilación nativa Swift 6 (macOS 15+)",
        aboutPrivacyBullet: "100% local sin telemetría — sincronización vía macOS EventKit",
        aboutAlmanacBullet: "Calendario lunar, 24 términos solares Meeus y festivos 2015–2027",
        aboutMeetingBullet: "Entrada rápida + unión en 1 clic a Zoom, Teams, Meet, Lark",
        aboutURLSchemeBullet: "Automatización URL: open toki://date/2026-12-31 o toki://today",
        aboutCreditsBullet: "Agradecimientos a los proyectos open source MacCalendar y holiday-cn",
        checkForUpdatesButton: "Buscar actualizaciones",
        checkingForUpdatesButton: "Buscando…",
        upToDateStatus: "Estás en la versión más reciente",
        downloadUpdateButton: "Descargar",
        repeatLabel: "Repetir",
        endRepeatLabel: "Terminar repetición",
        openInMapsButton: "Mapas",
        attendeesHeader: "Asistentes",
        unnamedParticipant: "Asistente",
        organizerBadge: "Organizador",
        youBadge: "Tú",
        groupDesktopWidget: "Widget de escritorio",
        showDesktopWidgetToggle: "Mostrar widget en el escritorio",
        widgetSizeLabel: "Tamaño del widget",
        widgetDescription: "Calendario, almanaque lunar, festivos y próximos eventos.",
        errCalendarDenied: "Sin acceso a Calendario. Actívalo en Ajustes del Sistema → Privacidad y seguridad → Calendarios.",
        errReminderDenied: "Sin acceso a Recordatorios. Actívalo en Ajustes del Sistema → Privacidad y seguridad → Recordatorios.",
        errNoWritableCalendar: "No se encontró ningún calendario editable.",
        errItemNotFound: "No se encontró el evento o recordatorio.",
        errEmptyTitle: "El título no puede estar vacío."
    )

    // MARK: - 8. Polish (pl)
    public static let pl = L10nStrings(
        followSystemLanguage: "Domyślny systemowy",
        languageLabel: "Język",
        todayShort: "Dziś",
        backToToday: "Wróć do dzisiaj (Space)",
        join: "Dołącz",
        create: "Utwórz",
        saveChanges: "Zapisz",
        cancel: "Anuluj",
        done: "Gotowe",
        edit: "Edytuj…",
        delete: "Usuń…",
        ongoing: "TRWA",
        allDay: "Cały dzień",
        reminderShort: "Zadanie",
        untitledEvent: "(Wydarzenie bez tytułu)",
        untitledReminder: "(Przypomnienie bez tytułu)",
        weekColumnHeader: "Tyd",
        offDayBadge: "OFF",
        workDayBadge: "WRK",
        jumpYearMonthTooltip: "Przejdź do roku / miesiąca (G)",
        pinnedTooltip: "Przypięto do biurka — kliknij, aby odpiąć (P)",
        previousMonthTooltip: "Poprzedni miesiąc ([)",
        nextMonthTooltip: "Następny miesiąc (])",
        quickCreateTooltip: "Szybkie dodawanie w języku naturalnym (N)",
        openFullEditorTooltip: "Otwórz pełny edytor",
        newEventWindowMenu: "Nowe okno wydarzenia… (⌘N)",
        collapseQuickEntryMenu: "Ukryj pasek szybkiego wpisu",
        expandQuickEntryMenu: "Szybkie dodawanie (N)",
        hideAgendaListMenu: "Ukryj listę wydarzeń",
        showAgendaListMenu: "Pokaż listę wydarzeń",
        unpinFromDesktopMenu: "Odepnij z biurka (P)",
        pinToDesktopMenu: "Przypnij na biurku (P)",
        preferencesMenu: "Ustawienia… (⌘,)",
        quitTokiMenu: "Zakończ Toki",
        openCalendarPanelMenu: "Otwórz kalendarz Toki",
        closeCalendarPanelMenu: "Zamknij kalendarz",
        createEventOnDayMenu: "Nowe wydarzenie tego dnia…",
        jumpButton: "Idź",
        quickEntryPlaceholder: "np. Review tomorrow from 15 to 16 /work lub !todo",
        tokenTitle: "Tytuł",
        tokenDate: "Data",
        tokenTime: "Czas",
        tokenDuration: "Trwanie",
        tokenCalendar: "Kalendarz",
        openSettingsButton: "Ustawienia",
        authorizeCalendarBanner: "Zezwól na dostęp do Kalendarza, aby synchronizować spotkania",
        authorizeButton: "Autoryzuj",
        openPrivacySettingsButton: "Prywatność",
        quickAlertMenu: "Przypomnienie",
        alertNone: "Brak",
        alertAtTime: "W chwili wydarzenia",
        alert5m: "5 minut przed",
        alert15m: "15 minut przed",
        alert30m: "30 minut przed",
        alert1h: "1 godzinę przed",
        alert1d: "1 dzień przed",
        copySummaryMenu: "Kopiuj podsumowanie",
        recurringDeletePrompt: "Wydarzenie cykliczne — wybierz zakres usunięcia:",
        deleteThisOnly: "Tylko to wydarzenie",
        deleteAllFuture: "Wszystkie przyszłe",
        newEventWindowTitle: "Nowe wydarzenie",
        editEventWindowTitle: "Edytuj wydarzenie",
        eventSegment: "Wydarzenie",
        reminderSegment: "Przypomnienie",
        smartFillPlaceholder: "Inteligentny wpis: Friday 14:00-15:30 Review /work",
        eventTitlePlaceholder: "Tytuł wydarzenia",
        reminderTitlePlaceholder: "Tytuł przypomnienia",
        locationOrLinkPlaceholder: "Miejsce lub link do spotkania",
        startTimeLabel: "Początek",
        dueTimeLabel: "Termin",
        endTimeLabel: "Koniec",
        urlPlaceholder: "URL (link do spotkania)",
        eventKitSyncHint: "Zmiany są automatycznie synchronizowane przez macOS EventKit",
        settingsWindowTitle: "Ustawienia Toki",
        tabGeneral: "Ogólne",
        tabCalendar: "Kalendarz",
        tabSchedule: "Harmonogram",
        tabMenuBar: "Pasek menu",
        tabAbout: "O aplikacji",
        groupApplication: "Aplikacja",
        launchAtLogin: "Uruchamiaj przy logowaniu",
        groupShortcuts: "Skróty klawiszowe",
        enableGlobalHotKey: "Włącz globalny skrót",
        toggleTokiHotKey: "Pokaż / ukryj Toki",
        recordShortcutPrompt: "Naciśnij skrót (Esc anuluje)…",
        keyboardNavigationTitle: "Nawigacja klawiaturą w panelu",
        keyboardNavigationDesc: "Space Dziś · ←/→ ±1 dzień · ↑/↓ ±1 tydz. · [/] ±1 mies. · N Szybki wpis · G Skok · P Przypnij · J Spotkanie",
        groupAppearance: "Wygląd",
        themeMode: "Motyw",
        themeLight: "Jasny",
        themeDark: "Ciemny",
        themeSystem: "Systemowy",
        windowTranslucent: "Półprzezroczyste rozmycie",
        backgroundMaterial: "Materiał tła",
        materialOpaque: "Nieprzezroczysty",
        groupCalendarView: "Widok kalendarza",
        weekStartsOn: "Pierwszy dzień tygodnia",
        sunday: "Niedziela",
        monday: "Poniedziałek",
        saturday: "Sobota",
        weekdaySymbolStyleLabel: "Styl dni tygodnia",
        weekdayStyleShort: "Krótki (Lokalny)",
        weekdayStyleVeryShort: "Zwarty (1 znak)",
        weekdayStyleEnglish: "Angielski (Sun / Mon)",
        showEventDots: "Pokaż kolorowe kropki wydarzeń",
        showWeekNumbersColumn: "Pokaż kolumnę numerów tygodni",
        rememberLastMonth: "Zapamiętaj ostatnio otwarty miesiąc",
        groupLunarAndHolidays: "Kalendarz księżycowy i święta",
        holidayRegionLabel: "Region dni ustawowo wolnych",
        showLunarCalendar: "Pokaż chiński kalendarz księżycowy",
        showSolarTermsAndHolidays: "Pokaż 24 okresy słoneczne i oznaczenia świąt",
        statutoryDataLabel: "Dane o dniach wolnych (2015–2027 wbudowane)",
        syncingButton: "Synchronizacja…",
        syncOnlineButton: "Aktualizuj online",
        syncInProgressMsg: "Pobieranie danych świątecznych z holiday-cn…",
        syncUpToDateMsg: "Dane są aktualne (2015–2027 wbudowane).",
        groupAgendaList: "Lista wydarzeń",
        showAgendaListToggle: "Pokaż listę wydarzeń",
        agendaDaysSpan: "Zakres dni",
        showWeekInSectionHeader: "Pokaż numer tygodnia w nagłówku dnia",
        integrateRemindersToggle: "Uwzględnij Przypomnienia Apple",
        groupNewEventDefaults: "Domyślne ustawienia nowych wydarzeń",
        defaultCalendarLabel: "Domyślny kalendarz",
        followSystemDefault: "Domyślny systemowy",
        defaultDurationLabel: "Domyślny czas trwania",
        groupSystemSync: "Synchronizacja systemowa i kalendarze",
        calendarPermissionLabel: "Dostęp do Kalendarza",
        reminderPermissionLabel: "Dostęp do Przypomnień",
        subscribedCalendarsLabel: "Widoczne kalendarze (iCloud / Google / Exchange)",
        manageButton: "Zarządzaj",
        permissionAuthorized: "Przyznano",
        permissionRequest: "Poproś o dostęp",
        permissionGoToSettings: "Ustawienia systemowe",
        manageCalendarsSheetTitle: "Widoczne kalendarze i listy",
        noCalendarsFoundHint: "Brak kalendarzy. Najpierw przyznaj uprawnienia w Ustawieniach systemowych.",
        groupMenuBarDisplay: "Pasek menu",
        menuBarModeLabel: "Tryb wyświetlania",
        modeIconAndClock: "Ikona + Zegar",
        modeIconOnly: "Tylko ikona",
        modeClockOnly: "Tylko zegar",
        iconStyleLabel: "Styl ikony daty",
        iconStyleBox: "Ramka z datą [30]",
        iconStyleHeader: "Kartka kalendarza [30]",
        iconStyleWeekday: "Dzień + Data [30]",
        iconStyleMinimal: "Minimalny symbol",
        showNextMeetingCountdown: "Pokaż następne spotkanie i odliczanie",
        groupStatusBarClock: "Zegar paska menu i strefy czasowe",
        enableCustomFormat: "Własny format (Emoji i wiele stref)",
        customFormatPlaceholder: "np. EEE d MMM HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "Szablony:",
        presetStandard: "Standard",
        presetSeconds: "Z sekundami",
        presetDualUTC: "Z UTC",
        presetNewYork: "Nowy Jork",
        showDateToggle: "Pokaż datę",
        showWeekdayToggle: "Pokaż dzień tygodnia",
        use24HourToggle: "Format 24-godzinny",
        showAMPMToggle: "Pokaż AM / PM",
        showSecondsToggle: "Pokaż sekundy",
        groupPanelHeaderClock: "Zegar w nagłówku panelu",
        showPanelClockToggle: "Pokaż duży zegar cyfrowy w panelu",
        secondaryTimeZoneLabel: "Dodatkowa strefa czasowa (np. UTC)",
        secondaryTimeZonePlaceholder: "np. UTC",
        aboutBuildSubtitle: "Natywna kompilacja Swift 6 (macOS 15+)",
        aboutPrivacyBullet: "100% lokalnie bez telemetrii — dwukierunkowa synchronizacja przez EventKit",
        aboutAlmanacBullet: "Kalendarz księżycowy, 24 okresy słoneczne Meeusa i święta 2015–2027",
        aboutMeetingBullet: "Szybki wpis + dołączanie jednym kliknięciem do Zoom, Teams, Meet, Lark",
        aboutURLSchemeBullet: "Automatyzacja URL: open toki://date/2026-12-31 lub toki://today",
        aboutCreditsBullet: "Podziękowania dla projektów open source MacCalendar oraz holiday-cn",
        checkForUpdatesButton: "Sprawdź aktualizacje",
        checkingForUpdatesButton: "Sprawdzanie…",
        upToDateStatus: "Masz najnowszą wersję",
        downloadUpdateButton: "Pobierz",
        repeatLabel: "Powtarzaj",
        endRepeatLabel: "Koniec powtarzania",
        openInMapsButton: "Mapy",
        attendeesHeader: "Uczestnicy",
        unnamedParticipant: "Uczestnik",
        organizerBadge: "Organizator",
        youBadge: "Ty",
        groupDesktopWidget: "Widżet na biurku",
        showDesktopWidgetToggle: "Pokaż widżet na biurku",
        widgetSizeLabel: "Rozmiar widżetu",
        widgetDescription: "Kalendarz, almanach księżycowy, święta i nadchodzące wydarzenia.",
        errCalendarDenied: "Brak dostępu do Kalendarza. Włącz go w Ustawieniach systemowych → Prywatność i ochrona → Kalendarze.",
        errReminderDenied: "Brak dostępu do Przypomnień. Włącz go w Ustawieniach systemowych → Prywatność i ochrona → Przypomnienia.",
        errNoWritableCalendar: "Nie znaleziono kalendarza z prawem zapisu.",
        errItemNotFound: "Nie znaleziono wydarzenia lub przypomnienia.",
        errEmptyTitle: "Tytuł nie może być pusty."
    )

    // MARK: - 9. Portuguese (Brazil) (pt-BR)
    public static let ptBR = L10nStrings(
        followSystemLanguage: "Padrão do Sistema",
        languageLabel: "Idioma",
        todayShort: "Hoje",
        backToToday: "Voltar para Hoje (Space)",
        join: "Entrar",
        create: "Criar",
        saveChanges: "Salvar",
        cancel: "Cancelar",
        done: "Concluído",
        edit: "Editar…",
        delete: "Excluir…",
        ongoing: "AGORA",
        allDay: "Dia todo",
        reminderShort: "Tarefa",
        untitledEvent: "(Evento sem título)",
        untitledReminder: "(Lembrete sem título)",
        weekColumnHeader: "Sem",
        offDayBadge: "OFF",
        workDayBadge: "WRK",
        jumpYearMonthTooltip: "Ir para Ano / Mês (G)",
        pinnedTooltip: "Fixado na mesa — clique para desafixar (P)",
        previousMonthTooltip: "Mês anterior ([)",
        nextMonthTooltip: "Próximo mês (])",
        quickCreateTooltip: "Criação rápida em linguagem natural (N)",
        openFullEditorTooltip: "Abrir editor completo",
        newEventWindowMenu: "Nova janela de evento… (⌘N)",
        collapseQuickEntryMenu: "Ocultar entrada rápida",
        expandQuickEntryMenu: "Entrada rápida (N)",
        hideAgendaListMenu: "Ocultar lista de agenda",
        showAgendaListMenu: "Mostrar lista de agenda",
        unpinFromDesktopMenu: "Desafixar da mesa (P)",
        pinToDesktopMenu: "Fixar painel na mesa (P)",
        preferencesMenu: "Ajustes… (⌘,)",
        quitTokiMenu: "Encerrar Toki",
        openCalendarPanelMenu: "Abrir calendário Toki",
        closeCalendarPanelMenu: "Fechar calendário",
        createEventOnDayMenu: "Novo evento neste dia…",
        jumpButton: "Ir",
        quickEntryPlaceholder: "ex: Review tomorrow from 15 to 16 /work ou !todo",
        tokenTitle: "Título",
        tokenDate: "Data",
        tokenTime: "Hora",
        tokenDuration: "Duração",
        tokenCalendar: "Calendário",
        openSettingsButton: "Ajustes",
        authorizeCalendarBanner: "Permita acesso ao Calendário para sincronizar eventos",
        authorizeButton: "Permitir",
        openPrivacySettingsButton: "Privacidade",
        quickAlertMenu: "Alerta rápido",
        alertNone: "Nenhum",
        alertAtTime: "Na hora do evento",
        alert5m: "5 minutos antes",
        alert15m: "15 minutos antes",
        alert30m: "30 minutos antes",
        alert1h: "1 hora antes",
        alert1d: "1 dia antes",
        copySummaryMenu: "Copiar resumo",
        recurringDeletePrompt: "Evento recorrente. Escolha como excluir:",
        deleteThisOnly: "Apenas este evento",
        deleteAllFuture: "Todos os futuros",
        newEventWindowTitle: "Novo Evento",
        editEventWindowTitle: "Editar Evento",
        eventSegment: "Evento",
        reminderSegment: "Lembrete",
        smartFillPlaceholder: "Preenchimento inteligente: Friday 14:00-15:30 Review /work",
        eventTitlePlaceholder: "Título do evento",
        reminderTitlePlaceholder: "Título do lembrete",
        locationOrLinkPlaceholder: "Local ou link da reunião",
        startTimeLabel: "Início",
        dueTimeLabel: "Prazo",
        endTimeLabel: "Fim",
        urlPlaceholder: "URL (link da reunião)",
        eventKitSyncHint: "Sincronizado automaticamente via macOS EventKit",
        settingsWindowTitle: "Ajustes do Toki",
        tabGeneral: "Geral",
        tabCalendar: "Calendário",
        tabSchedule: "Agenda",
        tabMenuBar: "Barra de Menus",
        tabAbout: "Sobre",
        groupApplication: "Aplicativo",
        launchAtLogin: "Iniciar no login",
        groupShortcuts: "Atalhos de teclado",
        enableGlobalHotKey: "Ativar atalho global",
        toggleTokiHotKey: "Abrir / fechar Toki",
        recordShortcutPrompt: "Pressione as teclas (Esc cancela)…",
        keyboardNavigationTitle: "Navegação por teclado no painel",
        keyboardNavigationDesc: "Space Hoje · ←/→ ±1 dia · ↑/↓ ±1 sem · [/] ±1 mês · N Entrada rápida · G Ir · P Fixar · J Reunião",
        groupAppearance: "Aparência",
        themeMode: "Tema",
        themeLight: "Claro",
        themeDark: "Escuro",
        themeSystem: "Sistema",
        windowTranslucent: "Transparência translúcida",
        backgroundMaterial: "Material de fundo",
        materialOpaque: "Opaco",
        groupCalendarView: "Grade do calendário",
        weekStartsOn: "Primeiro dia da semana",
        sunday: "Domingo",
        monday: "Segunda-feira",
        saturday: "Sábado",
        weekdaySymbolStyleLabel: "Estilo dos dias da semana",
        weekdayStyleShort: "Curto (Localizado)",
        weekdayStyleVeryShort: "Compacto (1 letra)",
        weekdayStyleEnglish: "Inglês (Sun / Mon)",
        showEventDots: "Mostrar pontos coloridos de eventos",
        showWeekNumbersColumn: "Mostrar coluna de número da semana",
        rememberLastMonth: "Lembrar último mês exibido",
        groupLunarAndHolidays: "Almanaque lunar e feriados",
        holidayRegionLabel: "Região de feriados",
        showLunarCalendar: "Mostrar calendário lunar chinês",
        showSolarTermsAndHolidays: "Mostrar 24 termos solares e feriados",
        statutoryDataLabel: "Feriados oficiais (2015–2027 incluídos)",
        syncingButton: "Sincronizando…",
        syncOnlineButton: "Atualizar online",
        syncInProgressMsg: "Sincronizando feriados via holiday-cn…",
        syncUpToDateMsg: "Dados atualizados (2015–2027 incluídos).",
        groupAgendaList: "Lista de agenda",
        showAgendaListToggle: "Mostrar lista de agenda",
        agendaDaysSpan: "Período exibido",
        showWeekInSectionHeader: "Mostrar semana no cabeçalho do dia",
        integrateRemindersToggle: "Incluir Lembretes da Apple",
        groupNewEventDefaults: "Padrões para novos eventos",
        defaultCalendarLabel: "Calendário padrão",
        followSystemDefault: "Padrão do sistema",
        defaultDurationLabel: "Duração padrão",
        groupSystemSync: "Sincronização do sistema e calendários",
        calendarPermissionLabel: "Acesso ao Calendário",
        reminderPermissionLabel: "Acesso aos Lembretes",
        subscribedCalendarsLabel: "Calendários visíveis (iCloud / Google / Exchange)",
        manageButton: "Gerenciar",
        permissionAuthorized: "Autorizado",
        permissionRequest: "Solicitar acesso",
        permissionGoToSettings: "Ajustes do Sistema",
        manageCalendarsSheetTitle: "Calendários e listas visíveis",
        noCalendarsFoundHint: "Nenhum calendário encontrado. Conceda permissão primeiro.",
        groupMenuBarDisplay: "Barra de Menus",
        menuBarModeLabel: "Modo de exibição",
        modeIconAndClock: "Ícone + Relógio",
        modeIconOnly: "Apenas ícone",
        modeClockOnly: "Apenas relógio",
        iconStyleLabel: "Estilo do ícone dinâmico",
        iconStyleBox: "Caixa com dia [30]",
        iconStyleHeader: "Folha de calendário [30]",
        iconStyleWeekday: "Dia + Data [30]",
        iconStyleMinimal: "Símbolo minimalista",
        showNextMeetingCountdown: "Mostrar próximo evento e contagem regressiva",
        groupStatusBarClock: "Relógio e fusos horários",
        enableCustomFormat: "Formato personalizado (Emoji e múltiplos fusos)",
        customFormatPlaceholder: "ex: EEE d MMM HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "Modelos:",
        presetStandard: "Padrão",
        presetSeconds: "Com segundos",
        presetDualUTC: "Com UTC",
        presetNewYork: "Nova York",
        showDateToggle: "Mostrar data",
        showWeekdayToggle: "Mostrar dia da semana",
        use24HourToggle: "Relógio de 24 horas",
        showAMPMToggle: "Mostrar AM / PM",
        showSecondsToggle: "Mostrar segundos",
        groupPanelHeaderClock: "Relógio no topo do painel",
        showPanelClockToggle: "Mostrar relógio digital no topo do painel",
        secondaryTimeZoneLabel: "Fuso secundário (ex: UTC / Asia/Tokyo)",
        secondaryTimeZonePlaceholder: "ex: UTC",
        aboutBuildSubtitle: "Build nativo Swift 6 (macOS 15+)",
        aboutPrivacyBullet: "100% local e sem telemetria — sincronização via macOS EventKit",
        aboutAlmanacBullet: "Calendário lunar, 24 termos solares Meeus e feriados 2015–2027",
        aboutMeetingBullet: "Entrada rápida + entrada em 1 clique para Zoom, Teams, Meet, Lark",
        aboutURLSchemeBullet: "Automação via URL: open toki://date/2026-12-31 ou toki://today",
        aboutCreditsBullet: "Agradecimentos aos projetos open source MacCalendar e holiday-cn",
        checkForUpdatesButton: "Verificar atualizações",
        checkingForUpdatesButton: "Verificando…",
        upToDateStatus: "Você já está na versão mais recente",
        downloadUpdateButton: "Baixar",
        repeatLabel: "Repetir",
        endRepeatLabel: "Fim da repetição",
        openInMapsButton: "Mapas",
        attendeesHeader: "Participantes",
        unnamedParticipant: "Participante",
        organizerBadge: "Organizador",
        youBadge: "Você",
        groupDesktopWidget: "Widget na Mesa",
        showDesktopWidgetToggle: "Mostrar widget na Mesa",
        widgetSizeLabel: "Tamanho do widget",
        widgetDescription: "Calendário, almanaque lunar, feriados e próximos compromissos.",
        errCalendarDenied: "Sem acesso ao Calendário. Ative em Ajustes do Sistema → Privacidade e Segurança → Calendários.",
        errReminderDenied: "Sem acesso aos Lembretes. Ative em Ajustes do Sistema → Privacidade e Segurança → Lembretes.",
        errNoWritableCalendar: "Nenhum calendário editável encontrado.",
        errItemNotFound: "Evento ou lembrete não encontrado.",
        errEmptyTitle: "O título não pode ficar vazio."
    )

    // MARK: - 10. Ukrainian (uk)
    public static let uk = L10nStrings(
        followSystemLanguage: "Системна за замовчуванням",
        languageLabel: "Мова",
        todayShort: "Сьог.",
        backToToday: "Перейти до сьогодні (Space)",
        join: "Увійти",
        create: "Створити",
        saveChanges: "Зберегти",
        cancel: "Скасувати",
        done: "Готово",
        edit: "Редагувати…",
        delete: "Видалити…",
        ongoing: "ЗАРАЗ",
        allDay: "Увесь день",
        reminderShort: "Завдання",
        untitledEvent: "(Подія без назви)",
        untitledReminder: "(Нагадування без назви)",
        weekColumnHeader: "Тиж",
        offDayBadge: "ВИХ",
        workDayBadge: "РОБ",
        jumpYearMonthTooltip: "Швидкий перехід до року / місяця (G)",
        pinnedTooltip: "Закріплено на столі — натисніть, щоб відкріпити (P)",
        previousMonthTooltip: "Попередній місяць ([)",
        nextMonthTooltip: "Наступний місяць (])",
        quickCreateTooltip: "Швидке створення природною мовою (N)",
        openFullEditorTooltip: "Відкрити повний редактор",
        newEventWindowMenu: "Нове вікно події… (⌘N)",
        collapseQuickEntryMenu: "Сховати швидкий ввід",
        expandQuickEntryMenu: "Швидке створення (N)",
        hideAgendaListMenu: "Сховати список подій",
        showAgendaListMenu: "Показати список подій",
        unpinFromDesktopMenu: "Відкріпити з робочого столу (P)",
        pinToDesktopMenu: "Закріпити на робочому столі (P)",
        preferencesMenu: "Налаштування… (⌘,)",
        quitTokiMenu: "Вийти з Toki",
        openCalendarPanelMenu: "Відкрити календар Toki",
        closeCalendarPanelMenu: "Закрити календар",
        createEventOnDayMenu: "Нова подія в цей день…",
        jumpButton: "Перейти",
        quickEntryPlaceholder: "напр.: Review tomorrow from 15 to 16 /work або !todo",
        tokenTitle: "Назва",
        tokenDate: "Дата",
        tokenTime: "Час",
        tokenDuration: "Тривалість",
        tokenCalendar: "Календар",
        openSettingsButton: "Налаштування",
        authorizeCalendarBanner: "Надайте доступ до Календаря для синхронізації подій",
        authorizeButton: "Дозволити",
        openPrivacySettingsButton: "Приватність",
        quickAlertMenu: "Нагадування",
        alertNone: "Немає",
        alertAtTime: "Під час події",
        alert5m: "За 5 хвилин",
        alert15m: "За 15 хвилин",
        alert30m: "За 30 хвилин",
        alert1h: "За 1 годину",
        alert1d: "За 1 день",
        copySummaryMenu: "Скопіювати опис",
        recurringDeletePrompt: "Це повторювана подія. Оберіть дію:",
        deleteThisOnly: "Лише цю подію",
        deleteAllFuture: "Усі майбутні події",
        newEventWindowTitle: "Нова подія",
        editEventWindowTitle: "Редагувати подію",
        eventSegment: "Подія",
        reminderSegment: "Нагадування",
        smartFillPlaceholder: "Розумний ввід: Friday 14:00-15:30 Review /work",
        eventTitlePlaceholder: "Назва події",
        reminderTitlePlaceholder: "Назва нагадування",
        locationOrLinkPlaceholder: "Місце або посилання на зустріч",
        startTimeLabel: "Початок",
        dueTimeLabel: "Термін",
        endTimeLabel: "Кінець",
        urlPlaceholder: "URL (посилання на зустріч)",
        eventKitSyncHint: "Зміни синхронізуються автоматично через macOS EventKit",
        settingsWindowTitle: "Налаштування Toki",
        tabGeneral: "Загальні",
        tabCalendar: "Календар",
        tabSchedule: "Розклад",
        tabMenuBar: "Рядок меню",
        tabAbout: "Про програму",
        groupApplication: "Програма",
        launchAtLogin: "Запускати під час входу",
        groupShortcuts: "Гарячі клавіші",
        enableGlobalHotKey: "Увімкнути глобальне скорочення",
        toggleTokiHotKey: "Відкрити / закрити Toki",
        recordShortcutPrompt: "Натисніть комбінацію (Esc)…",
        keyboardNavigationTitle: "Клавіатурна навігація в панелі",
        keyboardNavigationDesc: "Space Сьогодні · ←/→ ±1 д · ↑/↓ ±1 тиж · [/] ±1 міс · N Швидкий ввід · G Перехід · P Закріпити · J Зустріч",
        groupAppearance: "Вигляд",
        themeMode: "Тема",
        themeLight: "Світла",
        themeDark: "Темна",
        themeSystem: "Системна",
        windowTranslucent: "Напівпрозорий ефект скла",
        backgroundMaterial: "Матеріал фону",
        materialOpaque: "Непрозорий",
        groupCalendarView: "Сітка календаря",
        weekStartsOn: "Перший день тижня",
        sunday: "Неділя",
        monday: "Понеділок",
        saturday: "Субота",
        weekdaySymbolStyleLabel: "Стиль днів тижня",
        weekdayStyleShort: "Короткий (Локальний)",
        weekdayStyleVeryShort: "Компактний (1 симв.)",
        weekdayStyleEnglish: "Англійський (Sun / Mon)",
        showEventDots: "Показувати кольорові точки подій",
        showWeekNumbersColumn: "Показувати стовпець номерів тижнів",
        rememberLastMonth: "Пам’ятати останній відкритий місяць",
        groupLunarAndHolidays: "Місячний календар і свята",
        holidayRegionLabel: "Регіон державних свят",
        showLunarCalendar: "Показувати китайський місячний календар",
        showSolarTermsAndHolidays: "Показувати 24 сонячні сезони та позначки вихідних",
        statutoryDataLabel: "Графік офіційних свят (2015–2027 вбудовано)",
        syncingButton: "Оновлення…",
        syncOnlineButton: "Оновити онлайн",
        syncInProgressMsg: "Оновлення даних свят із holiday-cn…",
        syncUpToDateMsg: "Дані актуальні (2015–2027 вбудовано).",
        groupAgendaList: "Список подій",
        showAgendaListToggle: "Показувати список подій",
        agendaDaysSpan: "Період перегляду",
        showWeekInSectionHeader: "Показувати номер тижня в заголовку дня",
        integrateRemindersToggle: "Інтегрувати Нагадування Apple",
        groupNewEventDefaults: "Типові параметри нової події",
        defaultCalendarLabel: "Типовий календар",
        followSystemDefault: "Системний типовий",
        defaultDurationLabel: "Типова тривалість",
        groupSystemSync: "Системна синхронізація та календарі",
        calendarPermissionLabel: "Доступ до Календаря",
        reminderPermissionLabel: "Доступ до Нагадувань",
        subscribedCalendarsLabel: "Видимі календарі (iCloud / Google / Exchange)",
        manageButton: "Керувати",
        permissionAuthorized: "Дозволено",
        permissionRequest: "Надати доступ",
        permissionGoToSettings: "Системні параметри",
        manageCalendarsSheetTitle: "Видимі календарі та списки",
        noCalendarsFoundHint: "Календарів не знайдено. Спочатку надайте доступ у Системних параметрах.",
        groupMenuBarDisplay: "Рядок меню",
        menuBarModeLabel: "Режим відображення",
        modeIconAndClock: "Іконка + Годинник",
        modeIconOnly: "Лише іконка",
        modeClockOnly: "Лише час",
        iconStyleLabel: "Стиль динамічної іконки дати",
        iconStyleBox: "Рамка з числом [30]",
        iconStyleHeader: "Аркуш календаря [30]",
        iconStyleWeekday: "День + Число [30]",
        iconStyleMinimal: "Мінімальний символ",
        showNextMeetingCountdown: "Показувати наступну подію та відлік часу",
        groupStatusBarClock: "Годинник і часові пояси",
        enableCustomFormat: "Власний формат (Emoji та кілька поясів)",
        customFormatPlaceholder: "напр.: EEE d MMM HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "Шаблони:",
        presetStandard: "Стандарт",
        presetSeconds: "Із секундами",
        presetDualUTC: "Подвійний UTC",
        presetNewYork: "Нью-Йорк",
        showDateToggle: "Показувати дату",
        showWeekdayToggle: "Показувати день тижня",
        use24HourToggle: "24-годинний формат",
        showAMPMToggle: "Показувати AM / PM",
        showSecondsToggle: "Показувати секунди",
        groupPanelHeaderClock: "Годинник угорі панелі",
        showPanelClockToggle: "Показувати цифровий годинник угорі панелі",
        secondaryTimeZoneLabel: "Додатковий пояс (напр. UTC / Asia/Tokyo)",
        secondaryTimeZonePlaceholder: "напр. UTC",
        aboutBuildSubtitle: "Нативна збірка Swift 6 (macOS 15+)",
        aboutPrivacyBullet: "100% локально без телеметрії — двостороння синхронізація через EventKit",
        aboutAlmanacBullet: "Місячний альманах, 24 сонячні сезони Меуса та свята 2015–2027",
        aboutMeetingBullet: "Швидкий ввід + вхід в 1 клік у Zoom, Teams, Meet, Lark і Tencent",
        aboutURLSchemeBullet: "URL-автоматизація: open toki://date/2026-12-31 або toki://today",
        aboutCreditsBullet: "Подяка open-source проєктам MacCalendar та holiday-cn",
        checkForUpdatesButton: "Перевірити оновлення",
        checkingForUpdatesButton: "Перевірка…",
        upToDateStatus: "У вас найновіша версія",
        downloadUpdateButton: "Завантажити",
        repeatLabel: "Повторення",
        endRepeatLabel: "Кінець повторення",
        openInMapsButton: "Карти",
        attendeesHeader: "Учасники",
        unnamedParticipant: "Учасник",
        organizerBadge: "Організатор",
        youBadge: "Ви",
        groupDesktopWidget: "Віджет на робочому столі",
        showDesktopWidgetToggle: "Показувати віджет на робочому столі",
        widgetSizeLabel: "Розмір віджета",
        widgetDescription: "Календар, місячний альманах, свята та найближчі події.",
        errCalendarDenied: "Немає доступу до Календаря. Увімкніть його в Системних параметрах → Приватність і безпека → Календарі.",
        errReminderDenied: "Немає доступу до Нагадувань. Увімкніть його в Системних параметрах → Приватність і безпека → Нагадування.",
        errNoWritableCalendar: "Не знайдено календаря, доступного для запису.",
        errItemNotFound: "Подію або нагадування не знайдено.",
        errEmptyTitle: "Назва не може бути порожньою."
    )

    // MARK: - 11. Russian (ru)
    public static let ru = L10nStrings(
        followSystemLanguage: "Системный по умолчанию",
        languageLabel: "Язык интерфейса",
        todayShort: "Сег.",
        backToToday: "Вернуться к сегодня (Space)",
        join: "Войти",
        create: "Создать",
        saveChanges: "Сохранить",
        cancel: "Отмена",
        done: "Готово",
        edit: "Изменить…",
        delete: "Удалить…",
        ongoing: "ИДЁТ",
        allDay: "Весь день",
        reminderShort: "Задача",
        untitledEvent: "(Событие без названия)",
        untitledReminder: "(Напоминание без названия)",
        weekColumnHeader: "Нед",
        offDayBadge: "ВЫХ",
        workDayBadge: "РАБ",
        jumpYearMonthTooltip: "Быстрый переход к году / месяцу (G)",
        pinnedTooltip: "Закреплено на столе — нажмите, чтобы открепить (P)",
        previousMonthTooltip: "Предыдущий месяц ([)",
        nextMonthTooltip: "Следующий месяц (])",
        quickCreateTooltip: "Быстрый ввод на естественном языке (N)",
        openFullEditorTooltip: "Открыть полный редактор",
        newEventWindowMenu: "Новое окно события… (⌘N)",
        collapseQuickEntryMenu: "Скрыть строку быстрого ввода",
        expandQuickEntryMenu: "Быстрое создание (N)",
        hideAgendaListMenu: "Скрыть список событий",
        showAgendaListMenu: "Показать список событий",
        unpinFromDesktopMenu: "Открепить от рабочего стола (P)",
        pinToDesktopMenu: "Закрепить на рабочем столе (P)",
        preferencesMenu: "Настройки… (⌘,)",
        quitTokiMenu: "Завершить Toki",
        openCalendarPanelMenu: "Открыть календарь Toki",
        closeCalendarPanelMenu: "Закрыть календарь",
        createEventOnDayMenu: "Новое событие в этот день…",
        jumpButton: "Перейти",
        quickEntryPlaceholder: "напр.: Review tomorrow from 15 to 16 /work или !todo",
        tokenTitle: "Название",
        tokenDate: "Дата",
        tokenTime: "Время",
        tokenDuration: "Длит.",
        tokenCalendar: "Календарь",
        openSettingsButton: "Настройки",
        authorizeCalendarBanner: "Разрешите доступ к Календарю для синхронизации встреч",
        authorizeButton: "Разрешить",
        openPrivacySettingsButton: "Конфиденциальность",
        quickAlertMenu: "Уведомление",
        alertNone: "Нет",
        alertAtTime: "В момент события",
        alert5m: "За 5 минут",
        alert15m: "За 15 минут",
        alert30m: "За 30 минут",
        alert1h: "За 1 час",
        alert1d: "За 1 день",
        copySummaryMenu: "Скопировать описание",
        recurringDeletePrompt: "Это повторяющееся событие. Удалить:",
        deleteThisOnly: "Только это событие",
        deleteAllFuture: "Все будущие события",
        newEventWindowTitle: "Новое событие",
        editEventWindowTitle: "Изменить событие",
        eventSegment: "Событие",
        reminderSegment: "Напоминание",
        smartFillPlaceholder: "Умный ввод: Friday 14:00-15:30 Review /work",
        eventTitlePlaceholder: "Название события",
        reminderTitlePlaceholder: "Название напоминания",
        locationOrLinkPlaceholder: "Место или ссылка на встречу",
        startTimeLabel: "Начало",
        dueTimeLabel: "Срок",
        endTimeLabel: "Конец",
        urlPlaceholder: "URL (ссылка на видеовстречу)",
        eventKitSyncHint: "Изменения синхронизируются автоматически через macOS EventKit",
        settingsWindowTitle: "Настройки Toki",
        tabGeneral: "Основные",
        tabCalendar: "Календарь",
        tabSchedule: "События",
        tabMenuBar: "Строка меню",
        tabAbout: "О программе",
        groupApplication: "Приложение",
        launchAtLogin: "Запускать при входе в систему",
        groupShortcuts: "Сочетания клавиш",
        enableGlobalHotKey: "Включить глобальное сочетание",
        toggleTokiHotKey: "Открыть / закрыть Toki",
        recordShortcutPrompt: "Нажмите клавиши (Esc — отмена)…",
        keyboardNavigationTitle: "Навигация с клавиатуры в панели",
        keyboardNavigationDesc: "Space Сегодня · ←/→ ±1 д · ↑/↓ ±1 нед · [/] ±1 мес · N Быстрый ввод · G Переход · P Закрепить · J Встреча",
        groupAppearance: "Оформление",
        themeMode: "Тема",
        themeLight: "Светлая",
        themeDark: "Тёмная",
        themeSystem: "Системная",
        windowTranslucent: "Полупрозрачное размытие",
        backgroundMaterial: "Материал фона",
        materialOpaque: "Непрозрачный",
        groupCalendarView: "Сетка календаря",
        weekStartsOn: "Первый день недели",
        sunday: "Воскресенье",
        monday: "Понедельник",
        saturday: "Суббота",
        weekdaySymbolStyleLabel: "Стиль дней недели",
        weekdayStyleShort: "Короткий (Локальный)",
        weekdayStyleVeryShort: "Компактный (1 симв.)",
        weekdayStyleEnglish: "Английский (Sun / Mon)",
        showEventDots: "Показывать цветные точки событий",
        showWeekNumbersColumn: "Показывать столбец номеров недель",
        rememberLastMonth: "Запоминать последний открытый месяц",
        groupLunarAndHolidays: "Лунный календарь и праздники",
        holidayRegionLabel: "Регион государственных праздников",
        showLunarCalendar: "Показывать китайский лунный календарь",
        showSolarTermsAndHolidays: "Показывать 24 солнечных сезона и метки выходных",
        statutoryDataLabel: "График официальных выходных (2015–2027 встроено)",
        syncingButton: "Обновление…",
        syncOnlineButton: "Обновить онлайн",
        syncInProgressMsg: "Синхронизация данных выходных с holiday-cn…",
        syncUpToDateMsg: "Данные актуальны (2015–2027 встроено).",
        groupAgendaList: "Список расписания",
        showAgendaListToggle: "Показывать список событий",
        agendaDaysSpan: "Период отображения",
        showWeekInSectionHeader: "Показывать номер недели в заголовке дня",
        integrateRemindersToggle: "Интегрировать Напоминания Apple",
        groupNewEventDefaults: "Параметры новых событий",
        defaultCalendarLabel: "Календарь по умолчанию",
        followSystemDefault: "Системный по умолчанию",
        defaultDurationLabel: "Длительность по умолчанию",
        groupSystemSync: "Системная синхронизация и календари",
        calendarPermissionLabel: "Доступ к Календарю",
        reminderPermissionLabel: "Доступ к Напоминаниям",
        subscribedCalendarsLabel: "Видимые календари (iCloud / Google / Exchange)",
        manageButton: "Управлять",
        permissionAuthorized: "Разрешено",
        permissionRequest: "Запросить доступ",
        permissionGoToSettings: "Системные настройки",
        manageCalendarsSheetTitle: "Видимые календари и списки",
        noCalendarsFoundHint: "Календари не найдены. Сначала предоставьте доступ в Системных настройках.",
        groupMenuBarDisplay: "Строка меню",
        menuBarModeLabel: "Режим отображения",
        modeIconAndClock: "Иконка + Часы",
        modeIconOnly: "Только иконка",
        modeClockOnly: "Только время",
        iconStyleLabel: "Стиль динамической иконки даты",
        iconStyleBox: "Рамка с числом [30]",
        iconStyleHeader: "Лист календаря [30]",
        iconStyleWeekday: "День + Число [30]",
        iconStyleMinimal: "Минимальный символ",
        showNextMeetingCountdown: "Показывать следующую встречу и отсчёт",
        groupStatusBarClock: "Часы и часовые пояса",
        enableCustomFormat: "Свой формат (Emoji и несколько поясов)",
        customFormatPlaceholder: "напр.: EEE d MMM HH:mm | HH:mm@UTC 'UTC'",
        presetsLabel: "Шаблоны:",
        presetStandard: "Стандарт",
        presetSeconds: "С секундами",
        presetDualUTC: "Двойной UTC",
        presetNewYork: "Нью-Йорк",
        showDateToggle: "Показывать дату",
        showWeekdayToggle: "Показывать день недели",
        use24HourToggle: "24-часовой формат",
        showAMPMToggle: "Показывать AM / PM",
        showSecondsToggle: "Показывать секунды",
        groupPanelHeaderClock: "Часы вверху панели",
        showPanelClockToggle: "Показывать цифровые часы вверху панели",
        secondaryTimeZoneLabel: "Доп. часовой пояс (напр. UTC / Asia/Tokyo)",
        secondaryTimeZonePlaceholder: "напр. UTC",
        aboutBuildSubtitle: "Нативная сборка Swift 6 (macOS 15+)",
        aboutPrivacyBullet: "100% локально без телеметрии — двусторонняя синхронизация через EventKit",
        aboutAlmanacBullet: "Лунный календарь, 24 солнечных сезона Меуса и выходные 2015–2027",
        aboutMeetingBullet: "Быстрый ввод + вход в 1 клик в Zoom, Teams, Meet, Lark и Tencent",
        aboutURLSchemeBullet: "URL-автоматизация: open toki://date/2026-12-31 или toki://today",
        aboutCreditsBullet: "Благодарность open-source проектам MacCalendar и holiday-cn",
        checkForUpdatesButton: "Проверить обновления",
        checkingForUpdatesButton: "Проверка…",
        upToDateStatus: "У вас установлена последняя версия",
        downloadUpdateButton: "Скачать",
        repeatLabel: "Повтор",
        endRepeatLabel: "Конец повтора",
        openInMapsButton: "Карты",
        attendeesHeader: "Участники",
        unnamedParticipant: "Участник",
        organizerBadge: "Организатор",
        youBadge: "Вы",
        groupDesktopWidget: "Виджет на рабочем столе",
        showDesktopWidgetToggle: "Показывать виджет на рабочем столе",
        widgetSizeLabel: "Размер виджета",
        widgetDescription: "Календарь, лунный альманах, праздники и ближайшие события.",
        errCalendarDenied: "Нет доступа к Календарю. Включите его в Системных настройках → Конфиденциальность и безопасность → Календари.",
        errReminderDenied: "Нет доступа к Напоминаниям. Включите его в Системных настройках → Конфиденциальность и безопасность → Напоминания.",
        errNoWritableCalendar: "Не найден календарь, доступный для записи.",
        errItemNotFound: "Событие или напоминание не найдено.",
        errEmptyTitle: "Название не может быть пустым."
    )
}
