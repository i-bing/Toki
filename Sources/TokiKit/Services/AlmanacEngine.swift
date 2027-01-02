import Foundation

public struct HolidayCNFile: Codable, Sendable {
    public struct DayEntry: Codable, Sendable, Equatable {
        public let name: String
        public let date: String
        public let isOffDay: Bool
    }

    public let year: Int
    public let days: [DayEntry]
}

public final class AlmanacEngine: @unchecked Sendable {
    public static let shared = AlmanacEngine()

    private let lock = NSLock()
    private var solarTermsByYear: [Int: [String: String]] = [:]
    private var holidayEntriesByYear: [Int: [String: HolidayCNFile.DayEntry]] = [:]
    private var monthGridCache: [MonthGridCacheKey: [DayAlmanacInfo]] = [:]

    private struct MonthGridCacheKey: Hashable {
        let year: Int
        let month: Int
        let firstWeekday: Int
        let showLunar: Bool
        let showHolidaysAndTerms: Bool
        let language: ResolvedLanguage
        let holidayRegion: HolidayRegion
    }

    private static let heavenlyStems = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]
    private static let earthlyBranches = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]
    private static let zodiacAnimals = ["鼠", "牛", "虎", "兔", "龙", "蛇", "马", "羊", "猴", "鸡", "狗", "猪"]

    private static let lunarMonthNames = [
        "正月", "二月", "三月", "四月", "五月", "六月",
        "七月", "八月", "九月", "十月", "冬月", "腊月"
    ]

    private static let lunarDayNames = [
        "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
        "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
        "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"
    ]

    // Ordered from Sun ecliptic longitude 285 deg (小寒, early January) in 15 deg increments
    private static let solarTermNames = [
        "小寒", "大寒", "立春", "雨水", "惊蛰", "春分", "清明", "谷雨",
        "立夏", "小满", "芒种", "夏至", "小暑", "大暑",
        "立秋", "处暑", "白露", "秋分", "寒露", "霜降",
        "立冬", "小雪", "大雪", "冬至"
    ]

    private static let lunarFestivals: [String: String] = [
        "1-1": "春节",
        "1-15": "元宵节",
        "2-2": "龙抬头",
        "5-5": "端午节",
        "7-7": "七夕",
        "7-15": "中元节",
        "8-15": "中秋节",
        "9-9": "重阳节",
        "12-8": "腊八节"
    ]

    private static let statutoryCNLunarKeys: Set<String> = ["1-1", "5-5", "8-15"]

    private static let syncSession: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        return URLSession(configuration: config)
    }()

    private static let cachedBundledHolidaysDirectory: URL? = {
        let fm = FileManager.default
        if let mainResourceDir = Bundle.main.resourceURL {
            let candidates = [
                mainResourceDir.appendingPathComponent("Holidays", isDirectory: true),
                mainResourceDir.appendingPathComponent("Toki_TokiKit.bundle/Holidays", isDirectory: true),
                mainResourceDir.appendingPathComponent("Toki_TokiKit.bundle/Contents/Resources/Holidays", isDirectory: true)
            ]
            for dir in candidates where fm.fileExists(atPath: dir.path) {
                return dir
            }
        }
        for bundle in Bundle.allBundles + Bundle.allFrameworks {
            if let probe = bundle.url(forResource: "2026", withExtension: "json", subdirectory: "Holidays") {
                return probe.deletingLastPathComponent()
            }
        }
        let sourceFallback = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Resources/Holidays", isDirectory: true)
        return fm.fileExists(atPath: sourceFallback.path) ? sourceFallback : nil
    }()

    private let shanghaiTimeZone = TimeZone(identifier: "Asia/Shanghai") ?? .current
    private let utcTimeZone = TimeZone(secondsFromGMT: 0)!

    public init() {}

    public func invalidateCache() {
        lock.lock()
        holidayEntriesByYear.removeAll()
        monthGridCache.removeAll()
        lock.unlock()
        GlobalHolidayEngine.shared.invalidateCache()
    }

    public func trimMonthGridCache() {
        lock.lock()
        monthGridCache.removeAll()
        lock.unlock()
    }

    public func monthGrid(
        for monthAnchor: Date,
        firstWeekday: Int = 1, // 1 = Sunday, 2 = Monday, 7 = Saturday
        showLunar: Bool = true,
        showHolidaysAndTerms: Bool = true,
        language: ResolvedLanguage = .zhHans,
        holidayRegion: HolidayRegion = .cn,
        timeZone: TimeZone = .current
    ) -> [DayAlmanacInfo] {
        let effectiveRegion = holidayRegion.resolved
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        cal.firstWeekday = firstWeekday

        let comps = cal.dateComponents([.year, .month], from: monthAnchor)
        let year = comps.year ?? 2026
        let month = comps.month ?? 1

        let cacheKey = MonthGridCacheKey(
            year: year,
            month: month,
            firstWeekday: firstWeekday,
            showLunar: showLunar,
            showHolidaysAndTerms: showHolidaysAndTerms,
            language: language,
            holidayRegion: effectiveRegion
        )

        if timeZone.identifier == TimeZone.current.identifier {
            lock.lock()
            if let cached = monthGridCache[cacheKey] {
                lock.unlock()
                return cached
            }
            lock.unlock()
        }

        guard let firstOfMonth = cal.date(from: DateComponents(year: year, month: month, day: 1)) else {
            return []
        }

        let weekdayOfFirst = cal.component(.weekday, from: firstOfMonth)
        let leadingDays = (weekdayOfFirst - firstWeekday + 7) % 7
        guard let gridStart = cal.date(byAdding: .day, value: -leadingDays, to: firstOfMonth) else {
            return []
        }

        var cells: [DayAlmanacInfo] = []
        cells.reserveCapacity(42)

        var isoCal = Calendar(identifier: .iso8601)
        isoCal.timeZone = timeZone
        var chineseCal = Calendar(identifier: .chinese)
        chineseCal.timeZone = timeZone

        for offset in 0..<42 {
            guard let cellDate = cal.date(byAdding: .day, value: offset, to: gridStart) else { continue }
            let isCurrent = cal.component(.month, from: cellDate) == month
            cells.append(
                buildDayInfo(
                    for: cellDate,
                    isCurrentMonth: isCurrent,
                    showLunar: showLunar,
                    showHolidaysAndTerms: showHolidaysAndTerms,
                    language: language,
                    effectiveRegion: effectiveRegion,
                    greg: cal,
                    isoCal: isoCal,
                    chineseCal: chineseCal
                )
            )
        }

        if timeZone.identifier == TimeZone.current.identifier {
            lock.lock()
            if monthGridCache.count > 48 {
                monthGridCache.removeAll()
            }
            monthGridCache[cacheKey] = cells
            lock.unlock()
        }

        return cells
    }

    public func dayInfo(
        for date: Date,
        isCurrentMonth: Bool = true,
        showLunar: Bool = true,
        showHolidaysAndTerms: Bool = true,
        language: ResolvedLanguage = .zhHans,
        holidayRegion: HolidayRegion = .cn,
        timeZone: TimeZone = .current
    ) -> DayAlmanacInfo {
        let effectiveRegion = holidayRegion.resolved
        var greg = Calendar(identifier: .gregorian)
        greg.timeZone = timeZone

        var isoCal = Calendar(identifier: .iso8601)
        isoCal.timeZone = timeZone

        var chineseCal = Calendar(identifier: .chinese)
        chineseCal.timeZone = timeZone

        return buildDayInfo(
            for: date,
            isCurrentMonth: isCurrentMonth,
            showLunar: showLunar,
            showHolidaysAndTerms: showHolidaysAndTerms,
            language: language,
            effectiveRegion: effectiveRegion,
            greg: greg,
            isoCal: isoCal,
            chineseCal: chineseCal
        )
    }

    private func buildDayInfo(
        for date: Date,
        isCurrentMonth: Bool,
        showLunar: Bool,
        showHolidaysAndTerms: Bool,
        language: ResolvedLanguage,
        effectiveRegion: HolidayRegion,
        greg: Calendar,
        isoCal: Calendar,
        chineseCal: Calendar
    ) -> DayAlmanacInfo {
        let normalizedDate = greg.startOfDay(for: date)
        let gComps = greg.dateComponents([.year, .month, .day, .weekday], from: normalizedDate)
        let gYear = gComps.year ?? 2026
        let gMonth = gComps.month ?? 1
        let gDay = gComps.day ?? 1
        let weekday = gComps.weekday ?? 1
        let isWeekend = (weekday == 1 || weekday == 7)
        let isoWeek = isoCal.component(.weekOfYear, from: normalizedDate)

        // Probe noon in active timezone so midnight boundary shifts never distort Chinese lunar day
        let probeDate = greg.date(byAdding: .hour, value: 12, to: normalizedDate) ?? normalizedDate

        let lComps = chineseCal.dateComponents([.year, .month, .day, .isLeapMonth], from: probeDate)
        let cycleYear = max(lComps.year ?? 43, 1)
        let lMonth = min(max(lComps.month ?? 1, 1), 12)
        let lDay = min(max(lComps.day ?? 1, 1), 30)
        let isLeap = lComps.isLeapMonth ?? false

        let stem = Self.heavenlyStems[(cycleYear - 1) % 10]
        let branch = Self.earthlyBranches[(cycleYear - 1) % 12]
        let zodiac = Self.zodiacAnimals[(cycleYear - 1) % 12]
        let ganZhiZodiacYear = "\(stem)\(branch)\(zodiac)年"

        let baseMonthName = Self.lunarMonthNames[lMonth - 1]
        let lunarMonthName = isLeap ? "闰\(baseMonthName)" : baseMonthName
        let lunarDayName = Self.lunarDayNames[lDay - 1]
        let lunarFullText = "\(lunarMonthName)\(lunarDayName)"

        let dateKey = String(format: "%04d-%02d-%02d", gYear, gMonth, gDay)
        let monthDayKey = String(format: "%02d-%02d", gMonth, gDay)

        let statutoryBadge: StatutoryBadge?
        let regionalFestivalSubtitle: String?

        if !showHolidaysAndTerms || effectiveRegion == .none {
            statutoryBadge = nil
            regionalFestivalSubtitle = nil
        } else if effectiveRegion == .cn {
            if let entry = holidayEntry(forYear: gYear, month: gMonth, dateKey: dateKey) {
                statutoryBadge = entry.isOffDay ? .offDay : .workDay
            } else {
                statutoryBadge = nil
            }
            regionalFestivalSubtitle = nil
        } else {
            if let entry = GlobalHolidayEngine.shared.entry(for: effectiveRegion, year: gYear, dateKey: dateKey) {
                statutoryBadge = entry.isOffDay ? .offDay : .workDay
                regionalFestivalSubtitle = entry.displayName(in: language, region: effectiveRegion)
            } else {
                statutoryBadge = nil
                regionalFestivalSubtitle = nil
            }
        }

        let includeChineseAlmanacFestivals = showLunar || (effectiveRegion == .cn)
        let rawSolarTerm = showHolidaysAndTerms ? solarTerm(forYear: gYear, dateKey: dateKey) : nil
        let displaySolarTerm: String? = {
            guard let term = rawSolarTerm else { return nil }
            if term == "清明" && includeChineseAlmanacFestivals {
                return L10n.localizedChineseTraditionalFestival("清明节", language: language)
            }
            guard showLunar || (effectiveRegion == .cn && language.isChineseFamily) else { return nil }
            return term
        }()

        // Detect regional statutory holiday, traditional lunar festival, and localized fixed solar observances
        var festivalName: String? = regionalFestivalSubtitle
        if showHolidaysAndTerms && festivalName == nil {
            if includeChineseAlmanacFestivals {
                if !isLeap, let directLunarFestival = Self.lunarFestivals["\(lMonth)-\(lDay)"] {
                    if showLunar || language.isChineseFamily || Self.statutoryCNLunarKeys.contains("\(lMonth)-\(lDay)") {
                        festivalName = L10n.localizedChineseTraditionalFestival(directLunarFestival, language: language)
                    }
                } else if lMonth == 12 && (lDay == 29 || lDay == 30),
                          let nextNoon = greg.date(byAdding: .day, value: 1, to: probeDate) {
                    let nextLunar = chineseCal.dateComponents([.month, .day, .isLeapMonth], from: nextNoon)
                    if nextLunar.month == 1 && nextLunar.day == 1 && !(nextLunar.isLeapMonth ?? false) {
                        festivalName = L10n.localizedChineseTraditionalFestival("除夕", language: language)
                    }
                }
            }

            if festivalName == nil, rawSolarTerm == "清明", includeChineseAlmanacFestivals {
                festivalName = L10n.localizedChineseTraditionalFestival("清明节", language: language)
            }

            if festivalName == nil {
                festivalName = L10n.localizedFixedHoliday(
                    monthDay: monthDayKey,
                    language: language,
                    region: effectiveRegion
                )
            }
        }

        // Subtitle hierarchy matching Top Calendar 4.5 & MacCalendar
        let subtitle: String
        let subtitleKind: SubtitleKind

        if !showLunar && !showHolidaysAndTerms {
            subtitle = ""
            subtitleKind = .lunarDay
        } else if let fest = festivalName {
            subtitle = fest
            subtitleKind = .festival
        } else if let term = displaySolarTerm {
            subtitle = term
            subtitleKind = rawSolarTerm == "清明" ? .festival : .solarTerm
        } else if showLunar {
            if lDay == 1 {
                subtitle = lunarMonthName
                subtitleKind = .lunarMonthStart
            } else {
                subtitle = lunarDayName
                subtitleKind = .lunarDay
            }
        } else {
            subtitle = ""
            subtitleKind = .lunarDay
        }

        return DayAlmanacInfo(
            date: normalizedDate,
            dayNumber: gDay,
            isCurrentMonth: isCurrentMonth,
            isWeekend: isWeekend,
            isoWeekNumber: isoWeek,
            lunarMonthName: lunarMonthName,
            lunarDayName: lunarDayName,
            lunarFullText: lunarFullText,
            ganZhiZodiacYear: ganZhiZodiacYear,
            solarTerm: rawSolarTerm,
            festivalName: festivalName,
            statutoryBadge: statutoryBadge,
            subtitle: subtitle,
            subtitleKind: subtitleKind
        )
    }

    // MARK: - Holiday-CN Offline + Application Support Override Loader

    public static var appSupportHolidaysDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        return base.appendingPathComponent("Toki/Holidays", isDirectory: true)
    }

    public func syncHolidayDataFromUpstream(years: [Int]) async throws -> [Int] {
        let fm = FileManager.default
        let targetDir = Self.appSupportHolidaysDirectory
        try fm.createDirectory(at: targetDir, withIntermediateDirectories: true)

        var updatedYears: [Int] = []
        let session = Self.syncSession

        for year in years {
            try Task.checkCancellation()
            guard let url = URL(string: "https://raw.githubusercontent.com/NateScarlet/holiday-cn/master/\(year).json") else {
                continue
            }
            let (data, response) = try await session.data(from: url)
            guard let http = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }
            if http.statusCode == 204 || http.statusCode == 404 {
                continue
            }
            guard http.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            let parsed = try JSONDecoder().decode(HolidayCNFile.self, from: data)
            guard parsed.year == year else { continue }
            let dest = targetDir.appendingPathComponent("\(year).json")
            try data.write(to: dest, options: .atomic)
            updatedYears.append(year)
        }

        if !updatedYears.isEmpty {
            invalidateCache()
        }
        return updatedYears
    }

    private func holidayEntry(forYear year: Int, month: Int, dateKey: String) -> HolidayCNFile.DayEntry? {
        if let direct = singleYearHolidayEntry(forYear: year, dateKey: dateKey) {
            return direct
        }
        // Handle cross-year New Year holidays placed in adjacent year's JSON (e.g. "2022-12-31" inside 2023.json)
        if month == 12, let nextYearMatch = singleYearHolidayEntry(forYear: year + 1, dateKey: dateKey) {
            return nextYearMatch
        }
        if month == 1, let prevYearMatch = singleYearHolidayEntry(forYear: year - 1, dateKey: dateKey) {
            return prevYearMatch
        }
        return nil
    }

    private func singleYearHolidayEntry(forYear year: Int, dateKey: String) -> HolidayCNFile.DayEntry? {
        lock.lock()
        if let cached = holidayEntriesByYear[year] {
            lock.unlock()
            return cached[dateKey]
        }
        lock.unlock()

        let loaded = loadHolidayFile(forYear: year)
        lock.lock()
        holidayEntriesByYear[year] = loaded
        lock.unlock()
        return loaded[dateKey]
    }

    public static func bundledHolidayFileURLs(fileName: String, resourceStem: String) -> [URL] {
        if let dir = cachedBundledHolidaysDirectory {
            return [dir.appendingPathComponent(fileName)]
        }
        var urls: [URL] = []
        for bundle in Bundle.allBundles {
            if let url = bundle.url(forResource: resourceStem, withExtension: "json", subdirectory: "Holidays") {
                urls.append(url)
            }
        }
        let sourceFallback = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Resources/Holidays/\(fileName)")
        urls.append(sourceFallback)
        return urls
    }

    private func loadHolidayFile(forYear year: Int) -> [String: HolidayCNFile.DayEntry] {
        let fileName = "\(year).json"
        let candidateURLs = [Self.appSupportHolidaysDirectory.appendingPathComponent(fileName)]
            + Self.bundledHolidayFileURLs(fileName: fileName, resourceStem: "\(year)")

        for url in candidateURLs where FileManager.default.fileExists(atPath: url.path) {
            if let data = try? Data(contentsOf: url),
               let decoded = try? JSONDecoder().decode(HolidayCNFile.self, from: data) {
                var map: [String: HolidayCNFile.DayEntry] = [:]
                map.reserveCapacity(decoded.days.count)
                for entry in decoded.days {
                    map[entry.date] = entry
                }
                return map
            }
        }

        return computeAlgorithmicCNHolidays(forYear: year)
    }

    private func computeAlgorithmicCNHolidays(forYear year: Int) -> [String: HolidayCNFile.DayEntry] {
        guard (1970...2100).contains(year) else { return [:] }
        var map: [String: HolidayCNFile.DayEntry] = [:]

        func markOff(_ dateKey: String, _ name: String) {
            map[dateKey] = HolidayCNFile.DayEntry(name: name, date: dateKey, isOffDay: true)
        }

        markOff(String(format: "%04d-01-01", year), "元旦")
        markOff(String(format: "%04d-05-01", year), "劳动节")
        for d in 1...3 {
            markOff(String(format: "%04d-10-%02d", year, d), "国庆节")
        }

        let terms = computeSolarTerms(forYear: year)
        for (dateKey, term) in terms where term == "清明" {
            markOff(dateKey, "清明节")
        }

        var greg = Calendar(identifier: .gregorian)
        greg.timeZone = shanghaiTimeZone
        var chineseCal = Calendar(identifier: .chinese)
        chineseCal.timeZone = shanghaiTimeZone

        if let jan1 = greg.date(from: DateComponents(year: year, month: 1, day: 1, hour: 12)) {
            for offset in 0..<366 {
                guard let day = greg.date(byAdding: .day, value: offset, to: jan1) else { continue }
                let gc = greg.dateComponents([.year, .month, .day], from: day)
                guard gc.year == year else { continue }
                let key = String(format: "%04d-%02d-%02d", year, gc.month ?? 1, gc.day ?? 1)
                let lc = chineseCal.dateComponents([.month, .day, .isLeapMonth], from: day)
                guard !(lc.isLeapMonth ?? false) else { continue }

                if lc.month == 1 && (1...3).contains(lc.day ?? 0) {
                    markOff(key, "春节")
                } else if lc.month == 5 && lc.day == 5 {
                    markOff(key, "端午节")
                } else if lc.month == 8 && lc.day == 15 {
                    markOff(key, "中秋节")
                } else if lc.month == 12 && (lc.day == 29 || lc.day == 30),
                          let next = greg.date(byAdding: .day, value: 1, to: day) {
                    let nextLC = chineseCal.dateComponents([.month, .day, .isLeapMonth], from: next)
                    if nextLC.month == 1 && nextLC.day == 1 && !(nextLC.isLeapMonth ?? false) {
                        markOff(key, "除夕")
                    }
                }
            }
        }
        return map
    }

    // MARK: - 24 Solar Terms (Jean Meeus Ch. 25 Astronomical Solver in Asia/Shanghai)

    private func solarTerm(forYear year: Int, dateKey: String) -> String? {
        lock.lock()
        if let cached = solarTermsByYear[year] {
            lock.unlock()
            return cached[dateKey]
        }
        lock.unlock()

        let computed = computeSolarTerms(forYear: year)
        lock.lock()
        solarTermsByYear[year] = computed
        lock.unlock()
        return computed[dateKey]
    }

    private func computeSolarTerms(forYear year: Int) -> [String: String] {
        var shanghaiCal = Calendar(identifier: .gregorian)
        shanghaiCal.timeZone = shanghaiTimeZone

        var utcCal = Calendar(identifier: .gregorian)
        utcCal.timeZone = utcTimeZone

        var map: [String: String] = [:]
        map.reserveCapacity(24)

        for index in Self.solarTermNames.indices {
            guard let instant = dateOfSolarTerm(year: year, index: index, utcCalendar: utcCal) else {
                continue
            }
            let comps = shanghaiCal.dateComponents([.year, .month, .day], from: instant)
            if let y = comps.year, let m = comps.month, let d = comps.day, y == year {
                let key = String(format: "%04d-%02d-%02d", y, m, d)
                map[key] = Self.solarTermNames[index]
            }
        }
        return map
    }

    private func dateOfSolarTerm(year: Int, index: Int, utcCalendar: Calendar) -> Date? {
        let targetLongitude = Self.normalizedDegrees(285.0 + 15.0 * Double(index))
        guard var estimate = utcCalendar.date(from: DateComponents(year: year, month: 1, day: 1, hour: 0)) else {
            return nil
        }

        // Approximate day-of-year seed: index 0 (285 deg, 小寒) is ~Jan 5, index 23 (270 deg, 冬至) is ~Dec 21
        let approxDays: Double
        if index < 2 {
            approxDays = 5.0 + Double(index) * 15.0
        } else {
            approxDays = 35.0 + Double(index - 2) * 15.22
        }
        estimate = estimate.addingTimeInterval(approxDays * 86_400.0)

        for _ in 0..<20 {
            let jd = 2_440_587.5 + estimate.timeIntervalSince1970 / 86_400.0
            let actual = Self.sunApparentLongitude(julianDay: jd)
            let delta = Self.signedAngleDelta(target: targetLongitude, actual: actual)
            if abs(delta) < 1e-6 { break }
            estimate = estimate.addingTimeInterval((delta / 0.98564736) * 86_400.0)
        }
        return estimate
    }

    private static func normalizedDegrees(_ value: Double) -> Double {
        var deg = value.truncatingRemainder(dividingBy: 360.0)
        if deg < 0 { deg += 360.0 }
        return deg
    }

    private static func signedAngleDelta(target: Double, actual: Double) -> Double {
        normalizedDegrees(target - actual + 180.0) - 180.0
    }

    private static func sunApparentLongitude(julianDay jd: Double) -> Double {
        let T = (jd - 2_451_545.0) / 36_525.0
        let L0 = 280.46646 + 36_000.76983 * T + 0.0003032 * T * T
        let M = 357.52911 + 35_999.05029 * T - 0.0001537 * T * T
        let Mr = M * .pi / 180.0
        let C = (1.914602 - 0.004817 * T - 0.000014 * T * T) * sin(Mr)
            + (0.019993 - 0.000101 * T) * sin(2.0 * Mr)
            + 0.000289 * sin(3.0 * Mr)
        let omega = 125.04 - 1_934.136 * T
        return normalizedDegrees(L0 + C - 0.00569 - 0.00478 * sin(omega * .pi / 180.0))
    }
}
