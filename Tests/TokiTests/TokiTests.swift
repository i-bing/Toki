import AppKit
import EventKit
import Foundation
import SwiftUI
import Testing
@testable import TokiKit

@Suite("Toki Core Engines Verification")
struct TokiCoreTests {
    private let shanghaiTZ = TimeZone(identifier: "Asia/Shanghai")!

    private func makeDate(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 9, _ minute: Int = 0) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = shanghaiTZ
        return cal.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    @Test("Almanac: GanZhi Zodiac, Lunar Leap Month, Dynamic ChuXi, and Statutory Badges")
    func verifyChineseAlmanacAndHolidays() {
        let engine = AlmanacEngine()

        // 1. 2025-05-01 (Top Calendar s1.jpg benchmark: 劳动节 + 休 + 乙巳蛇年 四月初四)
        let may1 = engine.dayInfo(for: makeDate(2025, 5, 1), timeZone: shanghaiTZ)
        #expect(may1.ganZhiZodiacYear == "乙巳蛇年")
        #expect(may1.lunarFullText == "四月初四")
        #expect(may1.subtitle == "劳动节")
        #expect(may1.statutoryBadge == .offDay)

        // 2. 2025-05-02 (Holiday off-day badge 休, but subtitle remains 初五 rather than repeating 劳动节)
        let may2 = engine.dayInfo(for: makeDate(2025, 5, 2), timeZone: shanghaiTZ)
        #expect(may2.subtitle == "初五")
        #expect(may2.statutoryBadge == .offDay)

        // 3. 2025-04-04 (Qingming Solar Term + Statutory Off-Day)
        let qingming = engine.dayInfo(for: makeDate(2025, 4, 4), timeZone: shanghaiTZ)
        #expect(qingming.solarTerm == "清明")
        #expect(qingming.subtitle == "清明节")
        #expect(qingming.statutoryBadge == .offDay)

        // 4. 2025-07-25 (1st day of Leap 6th Lunar Month: 闰六月)
        let leapMonthStart = engine.dayInfo(for: makeDate(2025, 7, 25), timeZone: shanghaiTZ)
        #expect(leapMonthStart.lunarMonthName == "闰六月")
        #expect(leapMonthStart.subtitle == "闰六月")

        // 5. 2026 Spring Festival Make-up Workday (2026-02-14 班), Dynamic ChuXi (2026-02-16 腊月廿九 除夕), and Spring Festival (2026-02-17 丙午马年 正月初一)
        let makeUpDay = engine.dayInfo(for: makeDate(2026, 2, 14), timeZone: shanghaiTZ)
        #expect(makeUpDay.statutoryBadge == .workDay)

        let chuxi2026 = engine.dayInfo(for: makeDate(2026, 2, 16), timeZone: shanghaiTZ)
        #expect(chuxi2026.festivalName == "除夕")
        #expect(chuxi2026.subtitle == "除夕")
        #expect(chuxi2026.statutoryBadge == .offDay)

        let cny2026 = engine.dayInfo(for: makeDate(2026, 2, 17), timeZone: shanghaiTZ)
        #expect(cny2026.ganZhiZodiacYear == "丙午马年")
        #expect(cny2026.lunarFullText == "正月初一")
        #expect(cny2026.subtitle == "春节")
        #expect(cny2026.statutoryBadge == .offDay)

        // 6. 2015–2024 historical statutory holiday & make-up workday coverage (including cross-year 2022-12-31 in 2023.json)
        let victory2015 = engine.dayInfo(for: makeDate(2015, 9, 3), timeZone: shanghaiTZ)
        #expect(victory2015.statutoryBadge == .offDay)
        let makeUp2016 = engine.dayInfo(for: makeDate(2016, 2, 6), timeZone: shanghaiTZ)
        #expect(makeUp2016.statutoryBadge == .workDay)
        let oct2017 = engine.dayInfo(for: makeDate(2017, 10, 1), timeZone: shanghaiTZ)
        #expect(oct2017.statutoryBadge == .offDay)
        let cny2018 = engine.dayInfo(for: makeDate(2018, 2, 16), timeZone: shanghaiTZ)
        #expect(cny2018.statutoryBadge == .offDay)
        let labor2019 = engine.dayInfo(for: makeDate(2019, 5, 1), timeZone: shanghaiTZ)
        #expect(labor2019.statutoryBadge == .offDay)
        let oct2020 = engine.dayInfo(for: makeDate(2020, 10, 1), timeZone: shanghaiTZ)
        #expect(oct2020.statutoryBadge == .offDay)
        let makeUp2021 = engine.dayInfo(for: makeDate(2021, 2, 7), timeZone: shanghaiTZ)
        #expect(makeUp2021.statutoryBadge == .workDay)
        let cny2022 = engine.dayInfo(for: makeDate(2022, 2, 1), timeZone: shanghaiTZ)
        #expect(cny2022.statutoryBadge == .offDay)
        let crossYearNY2022 = engine.dayInfo(for: makeDate(2022, 12, 31), timeZone: shanghaiTZ)
        #expect(crossYearNY2022.statutoryBadge == .offDay)
        let midAutumn2023 = engine.dayInfo(for: makeDate(2023, 9, 29), timeZone: shanghaiTZ)
        #expect(midAutumn2023.statutoryBadge == .offDay)
        let makeUp2024 = engine.dayInfo(for: makeDate(2024, 2, 4), timeZone: shanghaiTZ)
        #expect(makeUp2024.statutoryBadge == .workDay)

        // 7. 2027 New Year's Day (verifies 2027 holiday-cn bundle)
        let ny2027 = engine.dayInfo(for: makeDate(2027, 1, 1), timeZone: shanghaiTZ)
        #expect(ny2027.subtitle == "元旦")
        #expect(ny2027.statutoryBadge == .offDay)

        // 8. 42-cell month grid invariant
        let decGrid = engine.monthGrid(for: makeDate(2026, 12, 1), firstWeekday: 1, timeZone: shanghaiTZ)
        #expect(decGrid.count == 42)
    }

    @Test("MeetingLinkDetector: Domestic and Global Video Conferencing Extraction")
    func verifyMeetingDetection() {
        let feishu = MeetingLinkDetector.detect(
            url: nil,
            location: nil,
            notes: "请准时参会：https://vc.feishu.cn/j/482910384。"
        )
        #expect(feishu?.service == .feishu)
        #expect(feishu?.url.absoluteString == "https://vc.feishu.cn/j/482910384")

        let tencent = MeetingLinkDetector.detect(
            url: nil,
            location: "腾讯会议 https://meeting.tencent.com/dm/XyZ98765)",
            notes: nil
        )
        #expect(tencent?.service == .tencentMeeting)
        #expect(tencent?.url.absoluteString == "https://meeting.tencent.com/dm/XyZ98765")

        let dingTalk = MeetingLinkDetector.detect(
            url: URL(string: "https://meeting.dingtalk.com/j/abc123xyz"),
            location: nil,
            notes: nil
        )
        #expect(dingTalk?.service == .dingTalk)

        let teams = MeetingLinkDetector.detect(
            url: nil,
            location: nil,
            notes: "Join at https://teams.microsoft.com/l/meetup-join/19%3ameeting_abc"
        )
        #expect(teams?.service == .teams)

        let zoom = MeetingLinkDetector.detect(
            url: nil,
            location: "https://us06web.zoom.us/j/81234567890",
            notes: nil
        )
        #expect(zoom?.service == .zoom)
    }

    @Test("QuickEntryParser: Bilingual Chinese and English Natural-Language Parsing")
    func verifyBilingualQuickEntry() {
        let ref = makeDate(2026, 12, 30, 10, 0) // Wednesday
        let calendars = [
            CalendarSourceInfo(id: "cal-work", title: "工作", accountName: "iCloud", color: .coralAccent, isReminderList: false, isEditable: true),
            CalendarSourceInfo(id: "cal-sport", title: "Sport", accountName: "iCloud", color: .holidayGreen, isReminderList: false, isEditable: true),
            CalendarSourceInfo(id: "rem-personal", title: "个人待办", accountName: "Reminders", color: .defaultBlue, isReminderList: true, isEditable: true)
        ]

        // 1. Chinese date + time range + /calendar fuzzy match
        let cn = QuickEntryParser.parse(
            input: "明天 15:00-16:30 产品架构评审 /工作",
            referenceDate: ref,
            availableCalendars: calendars,
            timeZone: shanghaiTZ
        )
        #expect(cn.cleanTitle == "产品架构评审")
        #expect(cn.matchedCalendar?.id == "cal-work")
        #expect(cn.isReminder == false)
        #expect(cn.startDate == makeDate(2026, 12, 31, 15, 0))
        #expect(cn.endDate == makeDate(2026, 12, 31, 16, 30))

        // 2. Chinese reminder flag + colloquial time + duration
        let rem = QuickEntryParser.parse(
            input: "!待办 后天 下午3点半 提交年度总结 45分钟 /个人",
            referenceDate: ref,
            availableCalendars: calendars,
            timeZone: shanghaiTZ
        )
        #expect(rem.isReminder == true)
        #expect(rem.cleanTitle == "提交年度总结")
        #expect(rem.matchedCalendar?.id == "rem-personal")
        #expect(rem.startDate == makeDate(2027, 1, 1, 15, 30))
        #expect(rem.endDate == makeDate(2027, 1, 1, 16, 15))

        // 3. English Calendr syntax
        let en = QuickEntryParser.parse(
            input: "Pickleball with Tom tomorrow from 10 to 12 /sport",
            referenceDate: ref,
            availableCalendars: calendars,
            timeZone: shanghaiTZ,
            language: .en
        )
        #expect(en.cleanTitle == "Pickleball with Tom")
        #expect(en.matchedCalendar?.id == "cal-sport")
        #expect(en.startDate == makeDate(2026, 12, 31, 10, 0))
        #expect(en.endDate == makeDate(2026, 12, 31, 12, 0))

        // 4. Localized token displayValues in non-Chinese UI language
        let enTokens = QuickEntryParser.parse(
            input: "!todo Design sync tomorrow at 2pm for 30 minutes",
            referenceDate: ref,
            timeZone: shanghaiTZ,
            language: .en
        )
        #expect(enTokens.isReminder == true)
        let tokenValues = enTokens.tokens.map(\.displayValue)
        #expect(tokenValues.contains("Reminder"))
        #expect(tokenValues.contains("30m"))
        #expect(!tokenValues.joined().contains("分钟"))

        let enAllDay = QuickEntryParser.parse(
            input: "Company offsite tomorrow all day",
            referenceDate: ref,
            timeZone: shanghaiTZ,
            language: .en
        )
        #expect(enAllDay.isAllDay == true)
        #expect(enAllDay.tokens.map(\.displayValue).contains("All-day"))

        // 5. Bilingual recurring event parsing (`每周三` & `every Monday` & `每个工作日`)
        let cnWeekly = QuickEntryParser.parse(
            input: "每周五 16:00 团队周会 /工作",
            referenceDate: ref, // 2026-12-30 Wednesday -> Friday is 2027-01-01
            availableCalendars: calendars,
            timeZone: shanghaiTZ,
            language: .zhHans
        )
        #expect(cnWeekly.recurrenceOption == .weekly)
        #expect(cnWeekly.cleanTitle == "团队周会")
        #expect(cnWeekly.startDate == makeDate(2027, 1, 1, 16, 0))

        let enWeekdays = QuickEntryParser.parse(
            input: "Standup every weekday at 9:30am",
            referenceDate: ref,
            timeZone: shanghaiTZ,
            language: .en
        )
        #expect(enWeekdays.recurrenceOption == .weekdays)
        #expect(enWeekdays.cleanTitle == "Standup")

        // 6. Regression: "每周天" / "每星期天" must resolve to Sunday .weekly (not .daily), and multi-space "every  day" -> .daily
        let cnSunday = QuickEntryParser.parse(
            input: "每周天 10:00 家庭聚餐",
            referenceDate: ref, // 2026-12-30 Wednesday -> Sunday is 2027-01-03
            timeZone: shanghaiTZ,
            language: .zhHans
        )
        #expect(cnSunday.recurrenceOption == .weekly)
        #expect(cnSunday.cleanTitle == "家庭聚餐")
        #expect(cnSunday.startDate == makeDate(2027, 1, 3, 10, 0))

        let multiSpaceDaily = QuickEntryParser.parse(
            input: "Standup every  day at 10am",
            referenceDate: ref,
            timeZone: shanghaiTZ,
            language: .en
        )
        #expect(multiSpaceDaily.recurrenceOption == .daily)
        #expect(multiSpaceDaily.cleanTitle == "Standup")
    }

    @Test("MenuBarFormatRenderer: Multi-Timezone Tokens and Next-Event Countdown")
    func verifyMenuBarFormatting() {
        let now = makeDate(2026, 12, 30, 14, 5) // 14:05 CST (UTC+8) -> 06:05 UTC -> 15:05 GMT+9
        let config = MenuBarClockConfig(
            useCustomFormat: true,
            customFormat: "HH:mm | HH:mm@UTC 'UTC' | HH:mm@GMT+9 'TYO'"
        )
        let rendered = MenuBarFormatRenderer.renderClock(
            now: now,
            config: config,
            defaultTimeZone: shanghaiTZ
        )
        #expect(rendered == "14:05 | 06:05 UTC | 15:05 TYO")
        #expect(config.requiresPerSecondTick == false)

        let secConfig = MenuBarClockConfig(useCustomFormat: true, customFormat: "HH:mm:ss 'sec'")
        #expect(secConfig.requiresPerSecondTick == true)

        let upcomingEvent = AgendaItem(
            id: "ev-1",
            entityIdentifier: "ev-1",
            kind: .event,
            title: "季度技术复盘会",
            calendarID: "c1",
            calendarTitle: "工作",
            color: .coralAccent,
            startDate: now.addingTimeInterval(15 * 60),
            endDate: now.addingTimeInterval(75 * 60),
            isAllDay: false,
            isRecurring: false,
            location: nil,
            notes: nil,
            url: nil,
            meeting: nil,
            alertMinutesBefore: 15
        )
        let suffix = MenuBarFormatRenderer.renderNextEventSuffix(items: [upcomingEvent], now: now)
        #expect(suffix == "季度技术复盘会 · 15分钟后")
    }

    @Test("PopoverRootView: Intrinsic Width and Bounded Height Regression Guard")
    @MainActor
    func verifyPopoverBoundedIntrinsicGeometry() {
        let suiteName = "com.yun.toki.test.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let settings = AppSettings(defaults: defaults)
        let store = AppStore(settings: settings)
        store.calendarAccess = .authorized

        // Populate 18 multi-day events (which previously caused ViewThatFits to blow NSPopover out to Height = 1050 and Width = 207)
        let base = Calendar.current.startOfDay(for: Date())
        store.windowItems = (0..<18).map { idx in
            let start = base.addingTimeInterval(Double((idx / 3) * 86_400 + (9 + (idx % 3) * 2) * 3600))
            return AgendaItem(
                id: "reg-\(idx)",
                entityIdentifier: "reg-\(idx)",
                kind: .event,
                title: "高密度回归测试会议 #\(idx)",
                calendarID: "c1",
                calendarTitle: "工作",
                color: .coralAccent,
                startDate: start,
                endDate: start.addingTimeInterval(3600),
                isAllDay: false,
                isRecurring: false,
                location: "会议室 A",
                notes: nil,
                url: nil,
                meeting: nil,
                alertMinutesBefore: 15
            )
        }

        let hosting = NSHostingView(rootView: PopoverRootView(store: store))
        hosting.layoutSubtreeIfNeeded()
        let denseSize = hosting.fittingSize

        // Must never collapse to 207px wide nor overflow to 1050px tall!
        #expect(denseSize.width >= 340 && denseSize.width <= 380)
        #expect(denseSize.height >= 380 && denseSize.height <= 740)

        // Switching to a date with 0 events must keep popover width & height strictly stable (zero bounce/flicker)
        if let emptyDay = Calendar.current.date(byAdding: .day, value: 20, to: base) {
            store.selectDate(emptyDay)
            hosting.rootView = PopoverRootView(store: store)
            hosting.layoutSubtreeIfNeeded()
            let emptySize = hosting.fittingSize
            #expect(abs(emptySize.width - denseSize.width) < 1.0)
            #expect(abs(emptySize.height - denseSize.height) < 1.0)
        }
    }

    @Test("L10n: All 12 Supported Languages, Locale Resolution, and Multi-Locale Formatting")
    @MainActor
    func verifyTwelveLanguagesAndFormatting() {
        #expect(ResolvedLanguage.allCases.count == 12)
        #expect(ResolvedLanguage.fromSystem(preferredLanguages: ["zh-Hant-TW"]) == .zhHant)
        #expect(ResolvedLanguage.fromSystem(preferredLanguages: ["zh-Hans-CN"]) == .zhHans)
        #expect(ResolvedLanguage.fromSystem(preferredLanguages: ["ja-JP"]) == .ja)
        #expect(ResolvedLanguage.fromSystem(preferredLanguages: ["es-MX"]) == .es)
        #expect(ResolvedLanguage.fromSystem(preferredLanguages: ["uk-UA"]) == .uk)
        #expect(ResolvedLanguage.fromSystem(preferredLanguages: ["unknown-XX"]) == .en)

        let sampleDate = makeDate(2026, 12, 31, 14, 30)
        for lang in ResolvedLanguage.allCases {
            let table = L10n.strings(for: lang)
            #expect(!table.settingsWindowTitle.isEmpty)
            #expect(!table.tabGeneral.isEmpty)
            #expect(!table.quitTokiMenu.isEmpty)

            let monthHeader = L10n.formatMonthHeader(sampleDate, language: lang)
            #expect(!monthHeader.isEmpty)

            let weekSymbols = WeekdaySymbolStyle.zhouChinese.symbols(firstWeekday: 2, language: lang)
            #expect(weekSymbols.count == 7)

            let countdown = L10n.formatNextEventCountdown(title: "Sync", minutes: 15, isOngoing: false, language: lang)
            #expect(countdown.contains("Sync"))
        }

        // Japanese 1-char weekday symbols must use Japanese kanji (日月火水木金土), not Chinese numbers
        let jaVeryShort = WeekdaySymbolStyle.shortChinese.symbols(firstWeekday: 1, language: .ja)
        #expect(jaVeryShort == ["日", "月", "火", "水", "木", "金", "土"])

        // Singular empty-agenda phrasing and AppKit menu shortcut stripping
        #expect(L10n.formatEmptyAgenda(days: 1, language: .en) == "No upcoming events today")
        #expect(!L10n.formatEmptyAgenda(days: 1, language: .en).contains("1 days"))
        #expect(L10n.stripInlineShortcutHint("Settings… (⌘,)") == "Settings…")

        // Verify non-CJK long-word languages (e.g. German & Russian) preserve bounded popover width & live error re-localization
        let suiteName = "com.yun.toki.i18n.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let settings = AppSettings(defaults: defaults)
        settings.appLanguage = .de
        let store = AppStore(settings: settings)
        store.activeServiceError = .calendarPermissionDenied
        #expect(store.activeErrorDisplayMessage == L10n.strings(for: ResolvedLanguage.de).errCalendarDenied)
        settings.appLanguage = .en
        #expect(store.activeErrorDisplayMessage == L10n.strings(for: ResolvedLanguage.en).errCalendarDenied)

        settings.appLanguage = .de
        let hosting = NSHostingView(rootView: PopoverRootView(store: store))
        hosting.layoutSubtreeIfNeeded()
        #expect(hosting.fittingSize.width >= 340 && hosting.fittingSize.width <= 380)
    }

    @Test("UpdateChecker: Semantic Version Comparison and Tag Normalization")
    func verifySemanticVersionComparison() {
        #expect(UpdateChecker.cleanVersionString("v0.0.2") == "0.0.2")
        #expect(UpdateChecker.cleanVersionString("V1.2.0") == "1.2.0")
        #expect(UpdateChecker.isRemoteVersionNewer(remoteTag: "v0.0.3", currentVersion: "0.0.2") == true)
        #expect(UpdateChecker.isRemoteVersionNewer(remoteTag: "v0.1.0", currentVersion: "0.0.9") == true)
        #expect(UpdateChecker.isRemoteVersionNewer(remoteTag: "v0.0.2", currentVersion: "0.0.2") == false)
        #expect(UpdateChecker.isRemoteVersionNewer(remoteTag: "v0.0.1", currentVersion: "0.0.2") == false)
        #expect(UpdateChecker.isRemoteVersionNewer(remoteTag: "v0.0.3", currentVersion: "0.0.3-beta.1") == true)

        for lang in ResolvedLanguage.allCases {
            let s = L10n.strings(for: lang)
            #expect(!s.checkForUpdatesButton.isEmpty)
            #expect(!s.upToDateStatus.isEmpty)
            #expect(L10n.formatUpdateAvailable(version: "0.0.3", language: lang).contains("0.0.3"))
        }
    }

    @Test("Recurrence, Global Holiday Subtitles, Maps Deep-Links, and Desktop Widget Geometry")
    @MainActor
    func verifyRecurrenceGlobalHolidaysMapsAndWidgets() {
        // 1. EKRecurrenceRule round-trip for all selectable presets
        let end = makeDate(2027, 6, 30)
        for option in EventRecurrenceRuleOption.selectableCases where option != .none {
            let rule = EventKitService.makeEKRecurrenceRule(option: option, endDate: end)
            #expect(rule != nil)
            let (parsedOption, parsedEnd) = EventKitService.parseRecurrenceOption(from: rule.map { [$0] })
            #expect(parsedOption == option)
            #expect(parsedEnd != nil)
        }
        #expect(EventKitService.parseRecurrenceOption(from: nil).0 == .none)

        // Custom EKRecurrenceRules (BYDAY=3TU, multi-day BYDAY, COUNT=N, multi-rule) must preserve as .customPreserved
        let thirdTuesdayMonthly = EKRecurrenceRule(
            recurrenceWith: .monthly,
            interval: 1,
            daysOfTheWeek: [EKRecurrenceDayOfWeek(.tuesday, weekNumber: 3)],
            daysOfTheMonth: nil,
            monthsOfTheYear: nil,
            weeksOfTheYear: nil,
            daysOfTheYear: nil,
            setPositions: nil,
            end: nil
        )
        #expect(EventKitService.parseRecurrenceOption(from: [thirdTuesdayMonthly]).0 == .customPreserved)

        let countBasedWeekly = EKRecurrenceRule(
            recurrenceWith: .weekly,
            interval: 1,
            end: EKRecurrenceEnd(occurrenceCount: 8)
        )
        #expect(EventKitService.parseRecurrenceOption(from: [countBasedWeekly]).0 == .customPreserved)

        let pinnedTuesdayWeekly = EKRecurrenceRule(
            recurrenceWith: .weekly,
            interval: 1,
            daysOfTheWeek: [EKRecurrenceDayOfWeek(.tuesday)],
            daysOfTheMonth: nil,
            monthsOfTheYear: nil,
            weeksOfTheYear: nil,
            daysOfTheYear: nil,
            setPositions: nil,
            end: nil
        )
        #expect(EventKitService.parseRecurrenceOption(from: [pinnedTuesdayWeekly]).0 == .customPreserved)

        if let dailyRule = EventKitService.makeEKRecurrenceRule(option: .daily) {
            #expect(EventKitService.parseRecurrenceOption(from: [dailyRule, dailyRule]).0 == .customPreserved)
        }
        #expect(EventKitService.isSameRecurrenceEnd(nil, nil) == true)
        #expect(EventKitService.isSameRecurrenceEnd(makeDate(2027, 6, 30, 9, 0), makeDate(2027, 6, 30, 23, 59)) == true)
        #expect(EventKitService.isSameRecurrenceEnd(makeDate(2027, 6, 30), nil) == false)

        // 2. Physical location cleaning & Apple Maps URL generation (ignoring virtual meeting platforms)
        #expect(MeetingLinkDetector.cleanPhysicalLocation(from: "Zoom") == nil)
        #expect(MeetingLinkDetector.cleanPhysicalLocation(from: "Microsoft Teams Meeting") == nil)
        #expect(MeetingLinkDetector.cleanPhysicalLocation(from: "Teams Meeting") == nil)
        #expect(MeetingLinkDetector.cleanPhysicalLocation(from: "Webex Meeting") == nil)
        #expect(MeetingLinkDetector.cleanPhysicalLocation(from: "腾讯会议") == nil)
        #expect(MeetingLinkDetector.cleanPhysicalLocation(from: "https://vc.feishu.cn/j/123456") == nil)
        #expect(MeetingLinkDetector.cleanPhysicalLocation(from: "Room 4B https://zoom.us/j/987654") == "Room 4B")
        let mapsURL = MeetingLinkDetector.appleMapsURL(for: "上海外滩 18 号")
        #expect(mapsURL?.host == "maps.apple.com")
        #expect(mapsURL?.query?.contains("q=") == true)

        // 3. Subscribed global holiday calendar detection & month-grid cell subtitle mapping
        #expect(EventKitService.isHolidayCalendarTitle("US Holidays", isEditable: false, isSubscription: true) == true)
        #expect(EventKitService.isHolidayCalendarTitle("日本の祝日", isEditable: false, isSubscription: true) == true)
        #expect(EventKitService.isHolidayCalendarTitle("Feiertage in Deutschland", isEditable: false, isSubscription: true) == true)
        #expect(EventKitService.isHolidayCalendarTitle("香港公眾假期", isEditable: false, isSubscription: true) == true)
        #expect(EventKitService.isHolidayCalendarTitle("Work", isEditable: true, isSubscription: false) == false)

        // Localized fixed international holidays across zh-Hant, zh-Hans, and non-Chinese UI
        let engine = AlmanacEngine()
        let xmasHant = engine.dayInfo(for: makeDate(2026, 12, 25), showLunar: true, language: .zhHant, timeZone: shanghaiTZ)
        #expect(xmasHant.subtitle == "聖誕節")
        let laborHant = engine.dayInfo(for: makeDate(2025, 5, 1), showLunar: true, language: .zhHant, timeZone: shanghaiTZ)
        #expect(laborHant.subtitle == "勞動節")
        let oct1EN = engine.dayInfo(for: makeDate(2026, 10, 1), showLunar: false, language: .en, holidayRegion: .us, timeZone: shanghaiTZ)
        #expect(oct1EN.festivalName == nil)
        let xmasDE = engine.dayInfo(for: makeDate(2026, 12, 25), showLunar: false, language: .de, timeZone: shanghaiTZ)
        #expect(xmasDE.subtitle == "Weihnachten")
        #expect(xmasDE.subtitleKind == .festival)

        let suiteName = "com.yun.toki.v3.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let settings = AppSettings(defaults: defaults)
        settings.appLanguage = .en
        settings.holidayRegion = .none
        settings.showLunar = false
        let store = AppStore(settings: settings)
        let jan2027 = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 1))!
        let mlkDay = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 18))!
        store.displayedMonth = jan2027
        store.calendarSources = [
            CalendarSourceInfo(
                id: "us-hol",
                title: "US Holidays",
                accountName: "Subscribed",
                color: .holidayGreen,
                isReminderList: false,
                isEditable: false,
                isHolidayCalendar: true
            )
        ]
        store.windowItems = [
            AgendaItem(
                id: "mlk",
                entityIdentifier: "mlk",
                kind: .event,
                title: "Martin Luther King Jr. Day",
                calendarID: "us-hol",
                calendarTitle: "US Holidays",
                color: .holidayGreen,
                startDate: mlkDay,
                endDate: mlkDay.addingTimeInterval(86_400),
                isAllDay: true,
                isRecurring: false,
                location: nil,
                notes: nil,
                url: nil,
                meeting: nil,
                alertMinutesBefore: nil,
                isHolidayEvent: true
            )
        ]

        let mlkCell = store.monthCells.first { Calendar.current.isDate($0.date, inSameDayAs: mlkDay) }
        #expect(mlkCell?.subtitle == "Martin Luther King Jr. Day")
        #expect(mlkCell?.subtitleKind == .festival)

        // 4. Desktop Widget Small / Medium / Large exact intrinsic geometry + negative multi-monitor coordinates + minute bucketing
        #expect(settings.desktopWidgetOriginX == nil)
        #expect(settings.desktopWidgetOriginY == nil)
        settings.desktopWidgetOriginX = -840.0
        settings.desktopWidgetOriginY = -120.0
        let reloadedSettings = AppSettings(defaults: defaults)
        #expect(reloadedSettings.desktopWidgetOriginX == -840.0)
        #expect(reloadedSettings.desktopWidgetOriginY == -120.0)

        // Multi-monitor negative coordinate retention & Small -> Large screen-edge clamping
        let leftScreen = NSRect(x: -1920, y: 0, width: 1920, height: 1055)
        let mainScreen = NSRect(x: 0, y: 0, width: 1440, height: 900)
        let preservedLeft = DesktopWidgetController.resolveClampedOrigin(
            savedX: -840,
            savedY: 200,
            size: TokiWidgetSize.medium.pointSize,
            screenVisibleFrames: [leftScreen, mainScreen],
            fallbackVisibleFrame: mainScreen
        )
        #expect(preservedLeft == NSPoint(x: -840, y: 200))

        let clampedLarge = DesktopWidgetController.resolveClampedOrigin(
            savedX: 1246,
            savedY: 706,
            size: TokiWidgetSize.large.pointSize,
            screenVisibleFrames: [leftScreen, mainScreen],
            fallbackVisibleFrame: mainScreen
        )
        #expect(clampedLarge.x == mainScreen.maxX - TokiWidgetSize.large.pointSize.width)
        #expect(clampedLarge.y == mainScreen.maxY - TokiWidgetSize.large.pointSize.height)

        // Cross-process WidgetPreferencesSnapshot loading & day-first widget upcoming ordering
        settings.appLanguage = .ja
        settings.firstWeekday = 2
        settings.showEventDots = false
        settings.hiddenCalendarIDs = ["hidden-cal-1"]
        let sharedPrefs = WidgetPreferencesSnapshot.load(from: defaults, fallback: defaults)
        #expect(sharedPrefs.language == .ja)
        #expect(sharedPrefs.firstWeekday == 2)
        #expect(sharedPrefs.showEventDots == false)
        #expect(sharedPrefs.hiddenCalendarIDs.contains("hidden-cal-1"))
        settings.appLanguage = .en
        settings.showEventDots = true
        settings.hiddenCalendarIDs = []

        let refNow = makeDate(2026, 12, 31, 10, 0)
        let todayAllDay = AgendaItem(
            id: "today-allday",
            entityIdentifier: "today-allday",
            kind: .event,
            title: "Today Offsite",
            calendarID: "c1",
            calendarTitle: "Work",
            color: .coralAccent,
            startDate: Calendar.current.startOfDay(for: refNow),
            endDate: Calendar.current.startOfDay(for: refNow).addingTimeInterval(86_399),
            isAllDay: true,
            isRecurring: false,
            location: nil,
            notes: nil,
            url: nil,
            meeting: nil,
            alertMinutesBefore: nil
        )
        let tomorrowTimed = AgendaItem(
            id: "tmr-timed",
            entityIdentifier: "tmr-timed",
            kind: .event,
            title: "Tomorrow Sync",
            calendarID: "c1",
            calendarTitle: "Work",
            color: .defaultBlue,
            startDate: refNow.addingTimeInterval(24 * 3600),
            endDate: refNow.addingTimeInterval(25 * 3600),
            isAllDay: false,
            isRecurring: false,
            location: nil,
            notes: nil,
            url: nil,
            meeting: nil,
            alertMinutesBefore: nil
        )
        let orderedUpcoming = AgendaItem.upcomingWidgetItems(from: [tomorrowTimed, todayAllDay], referenceNow: refNow)
        #expect(orderedUpcoming.map(\.id) == ["today-allday", "tmr-timed"])

        // Detail card bounded intrinsic height with both many attendees and long notes
        let denseDetailItem = AgendaItem(
            id: "dense-detail",
            entityIdentifier: "dense-detail",
            kind: .event,
            title: "Global Architecture & Security Review",
            calendarID: "c1",
            calendarTitle: "Work",
            color: .coralAccent,
            startDate: refNow,
            endDate: refNow.addingTimeInterval(3600),
            isAllDay: false,
            isRecurring: true,
            recurrenceOption: .weekly,
            location: "1 Infinite Loop, Cupertino https://zoom.us/j/123456789",
            notes: Array(repeating: "Detailed agenda bullet line for engineering review.", count: 16).joined(separator: "\n"),
            url: URL(string: "https://zoom.us/j/123456789"),
            meeting: DetectedMeeting(service: .zoom, url: URL(string: "https://zoom.us/j/123456789")!),
            alertMinutesBefore: 15,
            attendees: (1...8).map { idx in
                EventAttendeeInfo(id: "att-\(idx)", name: "Engineer \(idx)", email: "e\(idx)@example.com", status: .accepted, isOrganizer: idx == 1)
            }
        )
        let detailHost = NSHostingView(rootView: EventDetailPopoverView(store: store, item: denseDetailItem, onDismiss: {}))
        detailHost.layoutSubtreeIfNeeded()
        #expect(detailHost.fittingSize.height <= 520)

        store.now = makeDate(2026, 12, 31, 14, 20)
        let firstBucket = store.currentMinute
        store.now = store.now.addingTimeInterval(35)
        #expect(store.currentMinute == firstBucket)
        store.now = store.now.addingTimeInterval(30)
        #expect(store.currentMinute > firstBucket)

        let snapshotData = TokiWidgetSnapshotData.from(store: store)
        for widgetSize in TokiWidgetSize.allCases {
            let host = NSHostingView(
                rootView: TokiDesktopWidgetView(data: snapshotData, size: widgetSize, includeCardChrome: true, settings: settings)
            )
            host.layoutSubtreeIfNeeded()
            #expect(abs(host.fittingSize.width - widgetSize.pointSize.width) <= 2.0)
            #expect(abs(host.fittingSize.height - widgetSize.pointSize.height) <= 2.0)
        }
    }

    @Test("GlobalHolidayEngine: 17-Region Offline Bundles, Localized Badges, Make-up Workdays, and Algorithmic Fallback")
    func verifyGlobalStatutoryHolidaysAcrossRegions() {
        let engine = AlmanacEngine()

        // 1. System region auto-resolution & non-bundled explicit region safety
        #expect(HolidayRegion.resolveSystem(regionCode: "CN", preferredLanguages: ["en-US"]) == .cn)
        #expect(HolidayRegion.resolveSystem(regionCode: "US", preferredLanguages: ["zh-Hans"]) == .us)
        #expect(HolidayRegion.resolveSystem(regionCode: "JP", preferredLanguages: ["en-US"]) == .jp)
        #expect(HolidayRegion.resolveSystem(regionCode: "HK", preferredLanguages: ["zh-Hant-HK"]) == .hk)
        #expect(HolidayRegion.resolveSystem(regionCode: "TW", preferredLanguages: ["zh-Hant-TW"]) == .tw)
        #expect(HolidayRegion.resolveSystem(regionCode: "GB", preferredLanguages: ["en-GB"]) == .gb)
        #expect(HolidayRegion.resolveSystem(regionCode: "IT", preferredLanguages: ["it-IT"]) == .none)
        #expect(HolidayRegion.resolveSystem(regionCode: nil, preferredLanguages: ["zh-Hant-TW"]) == .tw)

        // 2. All 17 concrete regions must yield valid statutory holidays in 2027
        #expect(HolidayRegion.concreteRegions.count == 17)
        for region in HolidayRegion.concreteRegions {
            let janCells = engine.monthGrid(
                for: makeDate(2027, 1, 1),
                showLunar: false,
                showHolidaysAndTerms: true,
                language: .en,
                holidayRegion: region,
                timeZone: shanghaiTZ
            )
            let hasOffDay = janCells.contains { $0.statutoryBadge == .offDay }
            #expect(hasOffDay == true)
        }

        // 3. United States: 2027-11-25 Thanksgiving (EN & zh-Hans), while May 1 & Oct 1 must NOT be marked as US holidays
        let usThanksgivingEN = engine.dayInfo(
            for: makeDate(2027, 11, 25),
            showLunar: false,
            language: .en,
            holidayRegion: .us,
            timeZone: shanghaiTZ
        )
        #expect(usThanksgivingEN.statutoryBadge == .offDay)
        #expect(usThanksgivingEN.subtitle == "Thanksgiving Day")

        let usThanksgivingZH = engine.dayInfo(
            for: makeDate(2027, 11, 25),
            showLunar: true,
            language: .zhHans,
            holidayRegion: .us,
            timeZone: shanghaiTZ
        )
        #expect(usThanksgivingZH.statutoryBadge == .offDay)
        #expect(usThanksgivingZH.subtitle == "感恩节")

        let usMay1 = engine.dayInfo(
            for: makeDate(2027, 5, 1),
            showLunar: false,
            language: .en,
            holidayRegion: .us,
            timeZone: shanghaiTZ
        )
        #expect(usMay1.statutoryBadge == nil)
        #expect(usMay1.festivalName == nil)

        let usOct1ZH = engine.dayInfo(
            for: makeDate(2027, 10, 1),
            showLunar: true,
            language: .zhHans,
            holidayRegion: .us,
            timeZone: shanghaiTZ
        )
        #expect(usOct1ZH.statutoryBadge == nil)
        #expect(usOct1ZH.subtitle != "国庆节")

        // 4. Japan: 2027-01-11 Coming of Age Day in JA, EN, and zh-Hans
        let jpAdultJA = engine.dayInfo(for: makeDate(2027, 1, 11), showLunar: false, language: .ja, holidayRegion: .jp, timeZone: shanghaiTZ)
        #expect(jpAdultJA.statutoryBadge == .offDay)
        #expect(jpAdultJA.subtitle == "成人の日")

        let jpAdultZH = engine.dayInfo(for: makeDate(2027, 1, 11), showLunar: true, language: .zhHans, holidayRegion: .jp, timeZone: shanghaiTZ)
        #expect(jpAdultZH.subtitle == "成人之日")

        // 5. Hong Kong & Taiwan: HKSAR Establishment Day (Jul 1) vs Taiwan Double Tenth Day (Oct 10) & Make-up Workday (補行上班)
        let hkJul1 = engine.dayInfo(for: makeDate(2027, 7, 1), showLunar: true, language: .zhHant, holidayRegion: .hk, timeZone: shanghaiTZ)
        #expect(hkJul1.statutoryBadge == .offDay)
        #expect(hkJul1.subtitle.contains("香港"))

        let twOct10 = engine.dayInfo(for: makeDate(2026, 10, 10), showLunar: true, language: .zhHant, holidayRegion: .tw, timeZone: shanghaiTZ)
        #expect(twOct10.statutoryBadge == .offDay)
        #expect(twOct10.subtitle == "國慶日")

        let twMakeUpWorkday = engine.dayInfo(for: makeDate(2024, 2, 17), showLunar: true, language: .zhHant, holidayRegion: .tw, timeZone: shanghaiTZ)
        #expect(twMakeUpWorkday.statutoryBadge == .workDay)
        #expect(twMakeUpWorkday.subtitleKind == .lunarDay)

        // 6. UK (GB-ENG Bank Holiday inclusion) & Germany
        let gbEasterMon = engine.dayInfo(for: makeDate(2027, 3, 29), showLunar: false, language: .en, holidayRegion: .gb, timeZone: shanghaiTZ)
        #expect(gbEasterMon.statutoryBadge == .offDay)
        #expect(gbEasterMon.subtitle == "Easter Monday")

        let deUnity = engine.dayInfo(for: makeDate(2027, 10, 3), showLunar: false, language: .de, holidayRegion: .de, timeZone: shanghaiTZ)
        #expect(deUnity.statutoryBadge == .offDay)
        #expect(deUnity.subtitle == "Tag der Deutschen Einheit")

        // 7. Pure-Swift algorithmic fallback for far-future years outside 2020–2028 JSON (e.g. 2032)
        let us2032Thanksgiving = engine.dayInfo(for: makeDate(2032, 11, 25), showLunar: false, language: .en, holidayRegion: .us, timeZone: shanghaiTZ)
        #expect(us2032Thanksgiving.statutoryBadge == .offDay)
        #expect(us2032Thanksgiving.subtitle == "Thanksgiving Day")

        let de2032EasterMon = engine.dayInfo(for: makeDate(2032, 3, 29), showLunar: false, language: .de, holidayRegion: .de, timeZone: shanghaiTZ)
        #expect(de2032EasterMon.statutoryBadge == .offDay)
        #expect(de2032EasterMon.subtitle == "Ostermontag")

        // 8. Localized statutory badge labels across CJK, Latin, and Cyrillic languages
        #expect(L10n.strings(for: ResolvedLanguage.zhHans).offDayBadge == "休")
        #expect(L10n.strings(for: ResolvedLanguage.ja).workDayBadge == "出")
        #expect(L10n.strings(for: ResolvedLanguage.ko).offDayBadge == "휴")
        #expect(L10n.strings(for: ResolvedLanguage.en).offDayBadge == "OFF")
        #expect(L10n.strings(for: ResolvedLanguage.de).offDayBadge == "OFF")
        #expect(L10n.strings(for: ResolvedLanguage.uk).offDayBadge == "ВИХ")
        #expect(L10n.strings(for: ResolvedLanguage.ru).offDayBadge == "ВЫХ")

        // 9. Regressions: cross-year US Dec 31 observed New Year's Day, Taiwan 2026–2027 & 2020 調整上班, non-US Independence Day compaction, and CN 2028+ fallback + English localization
        let usCrossYear2027 = engine.dayInfo(for: makeDate(2027, 12, 31), showLunar: false, language: .en, holidayRegion: .us, timeZone: shanghaiTZ)
        #expect(usCrossYear2027.statutoryBadge == .offDay)
        #expect(usCrossYear2027.subtitle == "New Year's Day")

        let usCrossYear2021 = engine.dayInfo(for: makeDate(2021, 12, 31), showLunar: false, language: .en, holidayRegion: .us, timeZone: shanghaiTZ)
        #expect(usCrossYear2021.statutoryBadge == .offDay)

        let twQingming2026 = engine.dayInfo(for: makeDate(2026, 4, 5), showLunar: false, language: .en, holidayRegion: .tw, timeZone: shanghaiTZ)
        #expect(twQingming2026.statutoryBadge == .offDay)
        #expect(twQingming2026.subtitle == "Tomb Sweeping Day")

        let twTeachers2026 = engine.dayInfo(for: makeDate(2026, 9, 28), showLunar: false, language: .en, holidayRegion: .tw, timeZone: shanghaiTZ)
        #expect(twTeachers2026.statutoryBadge == .offDay)
        #expect(twTeachers2026.subtitle == "Teachers' Day")

        let twMakeup2020 = engine.dayInfo(for: makeDate(2020, 9, 26), showLunar: true, language: .zhHant, holidayRegion: .tw, timeZone: shanghaiTZ)
        #expect(twMakeup2020.statutoryBadge == .workDay)
        #expect(twMakeup2020.subtitleKind == .lunarDay)

        #expect(L10n.compactGridHolidayTitle("Independence Day") == "Independence")

        let cn2028Oct1EN = engine.dayInfo(for: makeDate(2028, 10, 1), showLunar: false, language: .en, holidayRegion: .cn, timeZone: shanghaiTZ)
        #expect(cn2028Oct1EN.statutoryBadge == .offDay)
        #expect(cn2028Oct1EN.subtitle == "National Day")

        let cn2026SpringEN = engine.dayInfo(for: makeDate(2026, 2, 17), showLunar: false, language: .en, holidayRegion: .cn, timeZone: shanghaiTZ)
        #expect(cn2026SpringEN.statutoryBadge == .offDay)
        #expect(cn2026SpringEN.subtitle == "Spring Festival")

        // 10. Regressions: no duplicate "(休)"/"(班)" subtitles, language-linked auto holiday region, mismatched subscribed holiday filtering, and Japanese Kanji lunar festivals
        #expect(HolidayRegion.system.resolved(for: .ja, systemRegionCode: "CN", preferredLanguages: ["zh-Hans-CN"]) == .jp)
        #expect(HolidayRegion.system.resolved(for: .ko, systemRegionCode: "CN", preferredLanguages: ["zh-Hans-CN"]) == .kr)
        #expect(HolidayRegion.system.resolved(for: .de, systemRegionCode: "CN", preferredLanguages: ["zh-Hans-CN"]) == .de)
        #expect(HolidayRegion.system.resolved(for: .en, systemRegionCode: "CN", preferredLanguages: ["zh-Hans-CN"]) == .us)
        #expect(HolidayRegion.system.resolved(for: .en, systemRegionCode: "GB", preferredLanguages: ["en-GB"]) == .gb)
        #expect(HolidayRegion.system.resolved(for: .zhHant, systemRegionCode: "HK", preferredLanguages: ["zh-Hant-HK"]) == .hk)
        #expect(HolidayRegion.system.resolved(for: .zhHant, systemRegionCode: "CN", preferredLanguages: ["zh-Hans-CN"]) == .tw)
        #expect(HolidayRegion.cn.resolved(for: .ja, systemRegionCode: "CN", preferredLanguages: ["zh-Hans-CN"]) == .cn)

        let cnJan2 = engine.dayInfo(for: makeDate(2027, 1, 2), showLunar: true, language: .zhHans, holidayRegion: .cn, timeZone: shanghaiTZ)
        #expect(cnJan2.statutoryBadge == .offDay)
        let cnJan2WithExt = cnJan2.applyingExternalHoliday("元旦 (休)", showHolidays: true)
        #expect(cnJan2WithExt.subtitle == cnJan2.subtitle)
        #expect(!cnJan2WithExt.subtitle.contains("休"))
        #expect(DayAlmanacInfo.isStatutoryBridgeAnnotation("春节[休]") == true)
        #expect(DayAlmanacInfo.isStatutoryBridgeAnnotation("国庆调休") == true)

        let cnJan31 = engine.dayInfo(for: makeDate(2027, 1, 31), showLunar: true, language: .zhHans, holidayRegion: .cn, timeZone: shanghaiTZ)
        #expect(cnJan31.statutoryBadge == .workDay)
        let cnJan31WithExt = cnJan31.applyingExternalHoliday("春节 (班)", showHolidays: true)
        #expect(cnJan31WithExt.subtitle == cnJan31.subtitle)
        #expect(!cnJan31WithExt.subtitle.contains("班"))

        let jaXiaoHan = engine.dayInfo(for: makeDate(2027, 1, 5), showLunar: true, language: .ja, holidayRegion: .jp, timeZone: shanghaiTZ)
        #expect(jaXiaoHan.subtitle == "小寒")
        #expect(jaXiaoHan.subtitleKind == .solarTerm)
        let jaXiaoHanWithExt = jaXiaoHan.applyingExternalHoliday("小寒", showHolidays: true)
        #expect(jaXiaoHanWithExt.subtitleKind == .solarTerm)

        let jaLaba = engine.dayInfo(for: makeDate(2027, 1, 15), showLunar: true, language: .ja, holidayRegion: .jp, timeZone: shanghaiTZ)
        #expect(jaLaba.subtitle == "臘八節")

        // Verify international holiday calendar region detection (including Japanese "中国の祝日" and trailing "US"/"UK")
        #expect(HolidayRegion.inferFromHolidayCalendarTitle("中国の祝日") == .cn)
        #expect(HolidayRegion.inferFromHolidayCalendarTitle("中国假日") == .cn)
        #expect(HolidayRegion.inferFromHolidayCalendarTitle("Jours fériés en Chine") == .cn)
        #expect(HolidayRegion.inferFromHolidayCalendarTitle("중국 공휴일") == .cn)
        #expect(HolidayRegion.inferFromHolidayCalendarTitle("Holidays in US") == .us)
        #expect(HolidayRegion.inferFromHolidayCalendarTitle("Holidays in UK") == .gb)
        #expect(L10n.holidayRegionName(.system, language: .fr, resolvedAutoRegion: .fr) == "Automatique (France)")
        #expect(L10n.holidayRegionName(.system, language: .es, resolvedAutoRegion: .es) == "Automático (España)")

        let cnSubHolidayItem = AgendaItem(
            id: "cn-oct1",
            entityIdentifier: "cn-oct1",
            kind: .event,
            title: "国庆节",
            calendarID: "cn-hol",
            calendarTitle: "中国の祝日",
            color: .holidayGreen,
            startDate: makeDate(2027, 10, 1),
            endDate: makeDate(2027, 10, 2),
            isAllDay: true,
            isRecurring: false,
            location: nil,
            notes: nil,
            url: nil,
            meeting: nil,
            alertMinutesBefore: nil,
            isHolidayEvent: true
        )
        let filteredForJP = DayAlmanacInfo.extractExternalHolidays(
            from: [cnSubHolidayItem],
            holidayCalendarIDs: ["cn-hol"],
            activeRegion: .jp
        )
        #expect(filteredForJP.isEmpty)
    }
}
