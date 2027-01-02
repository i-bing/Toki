import Foundation

public enum HolidayRegion: String, CaseIterable, Sendable, Equatable, Hashable, Identifiable, Codable {
    case system = "system"
    case none = "none"
    case cn = "CN"
    case hk = "HK"
    case tw = "TW"
    case jp = "JP"
    case kr = "KR"
    case sg = "SG"
    case au = "AU"
    case us = "US"
    case ca = "CA"
    case gb = "GB"
    case de = "DE"
    case fr = "FR"
    case es = "ES"
    case pl = "PL"
    case br = "BR"
    case ua = "UA"
    case ru = "RU"

    public var id: String { rawValue }

    public static var concreteRegions: [HolidayRegion] {
        allCases.filter { $0 != .system && $0 != .none }
    }

    public var resolved: HolidayRegion {
        if self != .system { return self }
        return Self.resolveSystem()
    }

    public func resolved(
        for appLanguage: AppLanguage,
        systemRegionCode: String? = Locale.current.region?.identifier,
        preferredLanguages: [String] = Locale.preferredLanguages
    ) -> HolidayRegion {
        if self != .system { return self }
        let systemRegion = Self.resolveSystem(regionCode: systemRegionCode, preferredLanguages: preferredLanguages)
        switch appLanguage {
        case .system:
            return systemRegion
        case .zhHans:
            return .cn
        case .zhHant:
            return systemRegion == .hk ? .hk : .tw
        case .ja:
            return .jp
        case .ko:
            return .kr
        case .de:
            return .de
        case .fr:
            return .fr
        case .es:
            return .es
        case .pl:
            return .pl
        case .ptBR:
            return .br
        case .uk:
            return .ua
        case .ru:
            return .ru
        case .en:
            let englishRegions: Set<HolidayRegion> = [.us, .gb, .ca, .au, .sg]
            return englishRegions.contains(systemRegion) ? systemRegion : .us
        }
    }

    public static func inferFromHolidayCalendarTitle(_ title: String) -> HolidayRegion? {
        let lower = title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !lower.isEmpty else { return nil }

        if lower.contains("香港") || lower.contains("hong kong") { return .hk }
        if lower.contains("台湾") || lower.contains("台灣") || lower.contains("taiwan") { return .tw }
        if lower.contains("中国") || lower.contains("中國") || lower.contains("china") || lower.contains("chinese")
            || lower.contains("chine") || lower.contains("중국") || lower.contains("кита") { return .cn }
        if lower.contains("日本") || lower.contains("japan") { return .jp }
        if lower.contains("韩国") || lower.contains("韓國") || lower.contains("대한민국") || lower.contains("한국") || lower.contains("korea") { return .kr }
        if lower.contains("新加坡") || lower.contains("singapore") { return .sg }
        if lower.contains("澳大利亚") || lower.contains("澳洲") || lower.contains("australia") { return .au }
        if lower.contains("美国") || lower.contains("美國") || lower.contains("united states")
            || lower.hasPrefix("us ") || lower.contains(" us ") || lower.hasSuffix(" us") || lower.contains("u.s.") { return .us }
        if lower.contains("加拿大") || lower.contains("canada") || lower.contains("canadian") { return .ca }
        if lower.contains("英国") || lower.contains("英國") || lower.contains("united kingdom")
            || lower.hasPrefix("uk ") || lower.contains(" uk ") || lower.hasSuffix(" uk") || lower.contains("british") { return .gb }
        if lower.contains("德国") || lower.contains("德國") || lower.contains("deutschland") || lower.contains("german") { return .de }
        if lower.contains("法国") || lower.contains("法國") || lower.contains("france") || lower.contains("french") { return .fr }
        if lower.contains("西班牙") || lower.contains("españa") || lower.contains("spain") || lower.contains("spanish") { return .es }
        if lower.contains("波兰") || lower.contains("波蘭") || lower.contains("polsce") || lower.contains("poland") || lower.contains("polish") { return .pl }
        if lower.contains("巴西") || lower.contains("brasil") || lower.contains("brazil") { return .br }
        if lower.contains("乌克兰") || lower.contains("烏克蘭") || lower.contains("україн") || lower.contains("ukrain") { return .ua }
        if lower.contains("俄罗斯") || lower.contains("俄羅斯") || lower.contains("росси") || lower.contains("russia") { return .ru }
        return nil
    }

    public static func resolveSystem(
        regionCode: String? = Locale.current.region?.identifier,
        preferredLanguages: [String] = Locale.preferredLanguages
    ) -> HolidayRegion {
        if let rawCode = regionCode?.trimmingCharacters(in: .whitespacesAndNewlines), !rawCode.isEmpty {
            if let mapped = mapISORegionCode(rawCode) {
                return mapped
            }
            // Explicit region outside our 17 bundled statutory schedules: avoid stamping wrong country's off/work badges
            return .none
        }

        // Fallback when Locale has no explicit region tag: check language-region tags first (e.g. "zh-Hant-TW", "en-GB")
        for langTag in preferredLanguages {
            let parts = langTag.replacingOccurrences(of: "_", with: "-").split(separator: "-")
            if parts.count >= 2 {
                for segment in parts.dropFirst() where segment.count == 2 || segment.count == 3 {
                    if let mapped = mapISORegionCode(String(segment)) {
                        return mapped
                    }
                }
            }
        }

        switch ResolvedLanguage.fromSystem(preferredLanguages: preferredLanguages) {
        case .zhHans: return .cn
        case .zhHant: return .tw
        case .ja: return .jp
        case .ko: return .kr
        case .de: return .de
        case .fr: return .fr
        case .es: return .es
        case .pl: return .pl
        case .ptBR: return .br
        case .uk: return .ua
        case .ru: return .ru
        case .en: return .us
        }
    }

    public static func mapISORegionCode(_ raw: String) -> HolidayRegion? {
        switch raw.uppercased() {
        case "CN", "CHN": return .cn
        case "HK", "HKG": return .hk
        case "TW", "TWN": return .tw
        case "JP", "JPN": return .jp
        case "KR", "KOR": return .kr
        case "SG", "SGP": return .sg
        case "AU", "AUS": return .au
        case "US", "USA": return .us
        case "CA", "CAN": return .ca
        case "GB", "GBR", "UK": return .gb
        case "DE", "DEU": return .de
        case "FR", "FRA": return .fr
        case "ES", "ESP": return .es
        case "PL", "POL": return .pl
        case "BR", "BRA": return .br
        case "UA", "UKR": return .ua
        case "RU", "RUS": return .ru
        default: return nil
        }
    }

    public var bundledYearRangeDescription: String {
        switch self {
        case .cn: return "2015–2027"
        case .tw: return "2017–2027"
        case .none: return ""
        case .system: return resolved.bundledYearRangeDescription
        default: return "2020–2028"
        }
    }
}

public struct RegionalHolidayEntry: Codable, Sendable, Equatable {
    public let date: String
    public let localName: String
    public let englishName: String
    public let zhHansName: String?
    public let zhHantName: String?
    public let isOffDay: Bool
    public let isBridgeOnly: Bool

    public init(
        date: String,
        localName: String,
        englishName: String,
        zhHansName: String? = nil,
        zhHantName: String? = nil,
        isOffDay: Bool = true,
        isBridgeOnly: Bool = false
    ) {
        self.date = date
        self.localName = localName
        self.englishName = englishName
        self.zhHansName = zhHansName
        self.zhHantName = zhHantName
        self.isOffDay = isOffDay
        self.isBridgeOnly = isBridgeOnly
    }

    public func displayName(in language: ResolvedLanguage, region: HolidayRegion) -> String? {
        guard !isBridgeOnly else { return nil }

        switch language {
        case .zhHans:
            if let zhHansName, !zhHansName.isEmpty { return zhHansName }
            return (region == .hk || region == .tw) ? localName : englishName
        case .zhHant:
            if let zhHantName, !zhHantName.isEmpty { return zhHantName }
            return (region == .hk || region == .tw) ? localName : englishName
        case .ja where region == .jp,
             .ko where region == .kr,
             .de where region == .de,
             .fr where region == .fr,
             .es where region == .es,
             .pl where region == .pl,
             .ptBR where region == .br,
             .uk where region == .ua,
             .ru where region == .ru:
            return localName
        default:
            return englishName.isEmpty ? localName : englishName
        }
    }
}

public struct RegionalHolidayBundleFile: Codable, Sendable {
    public let region: String
    public let years: [String: [RegionalHolidayEntry]]
}

public final class GlobalHolidayEngine: @unchecked Sendable {
    public static let shared = GlobalHolidayEngine()

    private let lock = NSLock()
    // Single-active-region lazy cache (~15-30 KB max footprint)
    private var loadedRegion: HolidayRegion?
    private var entriesByYear: [Int: [String: RegionalHolidayEntry]] = [:]

    public init() {}

    public func invalidateCache() {
        lock.lock()
        defer { lock.unlock() }
        loadedRegion = nil
        entriesByYear.removeAll()
    }

    private static let syncSession: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        return URLSession(configuration: config)
    }()

    public func entry(for rawRegion: HolidayRegion, year: Int, dateKey: String) -> RegionalHolidayEntry? {
        let region = rawRegion.resolved
        guard region != .none && region != .cn else { return nil }

        lock.lock()
        let needsLoad = (loadedRegion != region)
        if !needsLoad, let yearMap = entriesByYear[year] {
            let found = lookupInLockedMap(yearMap: yearMap, year: year, dateKey: dateKey)
            lock.unlock()
            return found
        }
        lock.unlock()

        if needsLoad {
            // Perform disk I/O and JSON decoding outside NSLock so concurrent readers are never blocked
            let loaded = loadBundledAndOverrideData(for: region)
            lock.lock()
            if loadedRegion != region {
                loadedRegion = region
                entriesByYear = loaded
            }
            if let yearMap = entriesByYear[year] {
                let found = lookupInLockedMap(yearMap: yearMap, year: year, dateKey: dateKey)
                lock.unlock()
                return found
            }
            lock.unlock()
        }

        // Pure-Swift offline algorithmic fallback for years outside the bundled JSON window (e.g. 2016 or 2030+)
        let fallbackMap = Self.computeAlgorithmicYear(region: region, year: year)
        lock.lock()
        if loadedRegion == region {
            entriesByYear[year] = fallbackMap
        }
        lock.unlock()
        return fallbackMap[dateKey]
    }

    private func lookupInLockedMap(
        yearMap: [String: RegionalHolidayEntry],
        year: Int,
        dateKey: String
    ) -> RegionalHolidayEntry? {
        if let found = yearMap[dateKey] {
            return found
        }
        // Probe adjacent year for cross-year observed New Year holidays (e.g. Dec 31 observed for Jan 1)
        let monthSlice = dateKey.dropFirst(5).prefix(2)
        if monthSlice == "12", let adj = entriesByYear[year + 1]?[dateKey] {
            return adj
        }
        if monthSlice == "01", let adj = entriesByYear[year - 1]?[dateKey] {
            return adj
        }
        return nil
    }

    // MARK: - Online Upstream Hot-Update (GovHK 1823 / Taiwan DGPA / Nager.Date v3)

    public func syncFromUpstream(region rawRegion: HolidayRegion, years: [Int]) async throws -> [Int] {
        let region = rawRegion.resolved
        guard region != .none && region != .cn else { return [] }
        try Task.checkCancellation()

        let targetDir = AlmanacEngine.appSupportHolidaysDirectory
        try FileManager.default.createDirectory(at: targetDir, withIntermediateDirectories: true)

        var syncedYears: Set<Int> = []
        if region == .hk {
            var byYear: [Int: [RegionalHolidayEntry]] = [:]
            do {
                byYear = try await fetchGovHK1823()
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                byYear = [:]
            }
            try Task.checkCancellation()
            for y in years {
                if let list = byYear[y], !list.isEmpty {
                    try writeYearOverride(region: region, year: y, entries: list, directory: targetDir)
                    syncedYears.insert(y)
                }
            }
            // Fallback to Nager.Date when 1823.gov.hk is unreachable or has not yet published a target year
            for y in years where !syncedYears.contains(y) {
                try Task.checkCancellation()
                if let list = try await fetchNagerYear(region: .hk, year: y), !list.isEmpty {
                    try writeYearOverride(region: .hk, year: y, entries: list, directory: targetDir)
                    syncedYears.insert(y)
                }
            }
        } else if region == .tw {
            for y in years {
                try Task.checkCancellation()
                if let list = try await fetchTaiwanDGPAYear(year: y), !list.isEmpty {
                    try writeYearOverride(region: .tw, year: y, entries: list, directory: targetDir)
                    syncedYears.insert(y)
                }
            }
        } else {
            let requestedSet = Set(years)
            let lookaheadYear = years.max().map { $0 + 1 }
            let fetchWindow = Array(Set(years + (lookaheadYear.map { [$0] } ?? []))).sorted()
            var byActualYear: [Int: [String: RegionalHolidayEntry]] = [:]
            for y in fetchWindow {
                try Task.checkCancellation()
                let isLookaheadOnly = !requestedSet.contains(y)
                do {
                    if let list = try await fetchNagerYear(region: region, year: y) {
                        for entry in list {
                            let actualY = Int(entry.date.prefix(4)) ?? y
                            byActualYear[actualY, default: [:]][entry.date] = entry
                        }
                    }
                } catch is CancellationError {
                    throw CancellationError()
                } catch {
                    // Do not let an optional maxYear+1 lookahead failure abort already-fetched target years
                    if !isLookaheadOnly {
                        throw error
                    }
                }
            }
            try Task.checkCancellation()
            for y in years {
                if let map = byActualYear[y], !map.isEmpty {
                    let sortedEntries = map.keys.sorted().compactMap { map[$0] }
                    try writeYearOverride(region: region, year: y, entries: sortedEntries, directory: targetDir)
                    syncedYears.insert(y)
                }
            }
        }

        if !syncedYears.isEmpty {
            invalidateCache()
        }
        return syncedYears.sorted()
    }

    private func writeYearOverride(
        region: HolidayRegion,
        year: Int,
        entries: [RegionalHolidayEntry],
        directory: URL
    ) throws {
        let dest = directory.appendingPathComponent("override_\(region.rawValue)_\(year).json")
        let data = try JSONEncoder().encode(entries)
        try data.write(to: dest, options: .atomic)
    }

    // MARK: - Bundle & Override Loader

    private func loadBundledAndOverrideData(for region: HolidayRegion) -> [Int: [String: RegionalHolidayEntry]] {
        var result: [Int: [String: RegionalHolidayEntry]] = [:]
        let stem = "region_\(region.rawValue)"
        let candidateURLs = AlmanacEngine.bundledHolidayFileURLs(fileName: "\(stem).json", resourceStem: stem)

        for url in candidateURLs where FileManager.default.fileExists(atPath: url.path) {
            if let data = try? Data(contentsOf: url),
               let decoded = try? JSONDecoder().decode(RegionalHolidayBundleFile.self, from: data) {
                for (yearStr, list) in decoded.years {
                    let fallbackYear = Int(yearStr) ?? 2026
                    for item in list {
                        let actualYear = Int(item.date.prefix(4)) ?? fallbackYear
                        result[actualYear, default: [:]][item.date] = item
                    }
                }
                break
            }
        }

        // Overlay any hot-updated override_<CODE>_<YEAR>.json files from Application Support
        let supportDir = AlmanacEngine.appSupportHolidaysDirectory
        let prefix = "override_\(region.rawValue)_"
        if let files = try? FileManager.default.contentsOfDirectory(at: supportDir, includingPropertiesForKeys: nil) {
            for fileURL in files where fileURL.lastPathComponent.hasPrefix(prefix) && fileURL.pathExtension == "json" {
                let nameStem = fileURL.deletingPathExtension().lastPathComponent
                let yearPart = String(nameStem.dropFirst(prefix.count))
                guard let y = Int(yearPart),
                      let data = try? Data(contentsOf: fileURL),
                      let list = try? JSONDecoder().decode([RegionalHolidayEntry].self, from: data),
                      !list.isEmpty else {
                    continue
                }
                var map: [String: RegionalHolidayEntry] = [:]
                for item in list {
                    let actualYear = Int(item.date.prefix(4)) ?? y
                    if actualYear == y {
                        map[item.date] = item
                    } else {
                        result[actualYear, default: [:]][item.date] = item
                    }
                }
                result[y] = map
            }
        }

        return result
    }

    // MARK: - Upstream Parsers

    private struct NagerAPIEntry: Decodable {
        let date: String
        let localName: String?
        let name: String
        let global: Bool
        let counties: [String]?
        let types: [String]?
    }

    private func fetchNagerYear(region: HolidayRegion, year: Int) async throws -> [RegionalHolidayEntry]? {
        guard let url = URL(string: "https://date.nager.at/api/v3/PublicHolidays/\(year)/\(region.rawValue)") else {
            return nil
        }
        let (data, response) = try await Self.syncSession.data(from: url)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        if http.statusCode == 204 || http.statusCode == 404 { return nil }
        guard http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        let rawList = try JSONDecoder().decode([NagerAPIEntry].self, from: Self.stripUTF8BOM(data))
        var countySetByKey: [String: Set<String>] = [:]
        for item in rawList {
            let k = "\(item.date)|\(item.name)"
            var set = countySetByKey[k] ?? []
            for c in item.counties ?? [] { set.insert(c) }
            countySetByKey[k] = set
        }

        var selected: [String: (RegionalHolidayEntry, Bool)] = [:]
        for item in rawList {
            let counties = item.counties ?? []
            let totalCounties = countySetByKey["\(item.date)|\(item.name)"]?.count ?? 0
            let keep = item.global
                || (region == .gb && counties.contains("GB-ENG"))
                || ((region == .ca || region == .au) && totalCounties >= 5)
            guard keep else { continue }

            let isPublic = (item.types ?? []).contains("Public")
            if let existing = selected[item.date], existing.1 && !isPublic {
                continue
            }
            let en = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let local = (item.localName ?? en).trimmingCharacters(in: .whitespacesAndNewlines)
            let zhPair = Self.lookupChineseTranslation(englishName: en, region: region)
            let entry = RegionalHolidayEntry(
                date: item.date,
                localName: local,
                englishName: en,
                zhHansName: zhPair?.0,
                zhHantName: zhPair?.1,
                isOffDay: true,
                isBridgeOnly: false
            )
            selected[item.date] = (entry, isPublic)
        }
        return selected.keys.sorted().compactMap { selected[$0]?.0 }
    }

    private struct GovHKRoot: Decodable {
        struct VCalendar: Decodable {
            struct VEvent: Decodable {
                let dtstart: [AnyCodableString]
                let summary: String?
            }
            let vevent: [VEvent]
        }
        let vcalendar: [VCalendar]
    }

    private struct AnyCodableString: Decodable {
        let stringValue: String?
        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            self.stringValue = try? container.decode(String.self)
        }
    }

    private func fetchGovHK1823() async throws -> [Int: [RegionalHolidayEntry]] {
        async let tcFetch = fetchGovHKFeed("tc")
        async let scFetch = fetchGovHKFeed("sc")
        async let enFetch = fetchGovHKFeed("en")
        let (tcMap, scMap, enMap) = try await (tcFetch, scFetch, enFetch)

        var byYear: [Int: [RegionalHolidayEntry]] = [:]
        for iso in tcMap.keys.sorted() {
            guard let y = Int(iso.prefix(4)), let tc = tcMap[iso] else { continue }
            let sc = scMap[iso] ?? tc
            let en = enMap[iso] ?? tc
            byYear[y, default: []].append(
                RegionalHolidayEntry(
                    date: iso,
                    localName: tc,
                    englishName: en,
                    zhHansName: sc,
                    zhHantName: tc,
                    isOffDay: true,
                    isBridgeOnly: false
                )
            )
        }
        return byYear
    }

    private func fetchGovHKFeed(_ langCode: String) async throws -> [String: String] {
        guard let url = URL(string: "https://www.1823.gov.hk/common/ical/\(langCode).json") else {
            return [:]
        }
        let (data, response) = try await Self.syncSession.data(from: url)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        if http.statusCode == 204 || http.statusCode == 404 { return [:] }
        guard http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let decoded = try JSONDecoder().decode(GovHKRoot.self, from: Self.stripUTF8BOM(data))
        var out: [String: String] = [:]
        for ev in decoded.vcalendar.first?.vevent ?? [] {
            guard let raw = ev.dtstart.first?.stringValue, raw.count == 8 else { continue }
            let iso = "\(raw.prefix(4))-\(raw.dropFirst(4).prefix(2))-\(raw.suffix(2))"
            if let summary = ev.summary?.trimmingCharacters(in: .whitespacesAndNewlines), !summary.isEmpty {
                out[iso] = summary
            }
        }
        return out
    }

    private struct TaiwanDGPAEntry: Decodable {
        let date: String
        let isHoliday: Bool
        let description: String?
    }

    private func fetchTaiwanDGPAYear(year: Int) async throws -> [RegionalHolidayEntry]? {
        guard let url = URL(string: "https://cdn.jsdelivr.net/gh/ruyut/TaiwanCalendar/data/\(year).json") else {
            return nil
        }
        let (data, response) = try await Self.syncSession.data(from: url)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        if http.statusCode == 204 || http.statusCode == 404 { return nil }
        guard http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let rawList = try JSONDecoder().decode([TaiwanDGPAEntry].self, from: Self.stripUTF8BOM(data))

        var out: [RegionalHolidayEntry] = []
        for item in rawList {
            let desc = (item.description ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !desc.isEmpty, item.date.count == 8 else { continue }
            let iso = "\(item.date.prefix(4))-\(item.date.dropFirst(4).prefix(2))-\(item.date.suffix(2))"
            let isBridge = !item.isHoliday
                || desc == "放假" || desc == "補假" || desc == "調整放假"
                || desc == "調整上班" || desc == "補行上班" || desc == "彈性放假"
                || desc.contains("補行上班") || desc.contains("調整上班") || desc.contains("調整放假")
                || (desc.hasSuffix("補假") && desc.count <= 4)
            let mapped = Self.twNameTable[desc]
            out.append(
                RegionalHolidayEntry(
                    date: iso,
                    localName: mapped?.1 ?? desc,
                    englishName: mapped?.2 ?? (item.isHoliday ? "Public Holiday" : "Make-up Workday"),
                    zhHansName: mapped?.0 ?? desc,
                    zhHantName: mapped?.1 ?? desc,
                    isOffDay: item.isHoliday,
                    isBridgeOnly: isBridge
                )
            )
        }
        return out
    }

    private static func stripUTF8BOM(_ data: Data) -> Data {
        if data.starts(with: [0xEF, 0xBB, 0xBF]) {
            return data.dropFirst(3)
        }
        return data
    }

    // MARK: - Pure-Swift Offline Algorithmic Fallback (For Years Outside Bundled JSON)

    public static func computeAlgorithmicYear(region: HolidayRegion, year: Int) -> [String: RegionalHolidayEntry] {
        guard (1970...2100).contains(year) else { return [:] }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!

        var list: [RegionalHolidayEntry] = []

        func fmt(_ date: Date) -> String {
            let c = cal.dateComponents([.year, .month, .day], from: date)
            return String(format: "%04d-%02d-%02d", c.year ?? year, c.month ?? 1, c.day ?? 1)
        }

        func makeDate(_ m: Int, _ d: Int, y: Int = year) -> Date? {
            cal.date(from: DateComponents(year: y, month: m, day: d, hour: 12))
        }

        func nthWeekday(_ nth: Int, weekday: Int, month: Int) -> Date? {
            guard let first = makeDate(month, 1) else { return nil }
            let firstWD = cal.component(.weekday, from: first)
            let offset = (weekday - firstWD + 7) % 7 + (nth - 1) * 7
            return cal.date(byAdding: .day, value: offset, to: first)
        }

        func lastWeekday(_ weekday: Int, month: Int) -> Date? {
            guard let nextMonthFirst = (month == 12 ? makeDate(1, 1, y: year + 1) : makeDate(month + 1, 1)),
                  let lastDay = cal.date(byAdding: .day, value: -1, to: nextMonthFirst) else {
                return nil
            }
            let lastWD = cal.component(.weekday, from: lastDay)
            let back = (lastWD - weekday + 7) % 7
            return cal.date(byAdding: .day, value: -back, to: lastDay)
        }

        func add(_ date: Date?, local: String, en: String, zhS: String, zhT: String) {
            guard let date else { return }
            let c = cal.dateComponents([.year], from: date)
            guard c.year == year else { return }
            list.append(
                RegionalHolidayEntry(
                    date: fmt(date),
                    localName: local,
                    englishName: en,
                    zhHansName: zhS,
                    zhHantName: zhT,
                    isOffDay: true,
                    isBridgeOnly: false
                )
            )
        }

        func usObserved(_ date: Date?) -> Date? {
            guard let date else { return nil }
            let wd = cal.component(.weekday, from: date)
            if wd == 7 { return cal.date(byAdding: .day, value: -1, to: date) } // Sat -> Fri
            if wd == 1 { return cal.date(byAdding: .day, value: 1, to: date) }  // Sun -> Mon
            return date
        }

        let easter = easterSunday(year: year, calendar: cal)
        let goodFriday = easter.flatMap { cal.date(byAdding: .day, value: -2, to: $0) }
        let easterMonday = easter.flatMap { cal.date(byAdding: .day, value: 1, to: $0) }
        let ascension = easter.flatMap { cal.date(byAdding: .day, value: 39, to: $0) }
        let whitMonday = easter.flatMap { cal.date(byAdding: .day, value: 50, to: $0) }
        let corpusChristi = easter.flatMap { cal.date(byAdding: .day, value: 60, to: $0) }

        switch region {
        case .us:
            add(usObserved(makeDate(1, 1)), local: "New Year's Day", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            if let nyNext = usObserved(makeDate(1, 1, y: year + 1)) {
                add(nyNext, local: "New Year's Day", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            }
            if year >= 1986 {
                add(nthWeekday(3, weekday: 2, month: 1), local: "Martin Luther King, Jr. Day", en: "Martin Luther King, Jr. Day", zhS: "马丁·路德·金日", zhT: "馬丁·路德·金日")
            }
            add(nthWeekday(3, weekday: 2, month: 2), local: "Presidents Day", en: "Presidents Day", zhS: "总统日", zhT: "總統日")
            add(lastWeekday(2, month: 5), local: "Memorial Day", en: "Memorial Day", zhS: "阵亡将士纪念日", zhT: "陣亡將士紀念日")
            if year >= 2021 {
                add(usObserved(makeDate(6, 19)), local: "Juneteenth", en: "Juneteenth", zhS: "六月节", zhT: "六月節")
            }
            add(usObserved(makeDate(7, 4)), local: "Independence Day", en: "Independence Day", zhS: "独立日", zhT: "獨立日")
            add(nthWeekday(1, weekday: 2, month: 9), local: "Labor Day", en: "Labor Day", zhS: "劳工节", zhT: "勞工節")
            add(nthWeekday(2, weekday: 2, month: 10), local: "Columbus Day", en: "Columbus Day", zhS: "哥伦布日", zhT: "哥倫布日")
            add(usObserved(makeDate(11, 11)), local: "Veterans Day", en: "Veterans Day", zhS: "退伍军人节", zhT: "退伍軍人節")
            add(nthWeekday(4, weekday: 5, month: 11), local: "Thanksgiving Day", en: "Thanksgiving Day", zhS: "感恩节", zhT: "感恩節")
            add(usObserved(makeDate(12, 25)), local: "Christmas Day", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")

        case .jp:
            add(makeDate(1, 1), local: "元日", en: "New Year's Day", zhS: "元日", zhT: "元日")
            add(nthWeekday(2, weekday: 2, month: 1), local: "成人の日", en: "Coming of Age Day", zhS: "成人之日", zhT: "成人之日")
            add(makeDate(2, 11), local: "建国記念の日", en: "Foundation Day", zhS: "建国纪念日", zhT: "建國紀念日")
            if year >= 2020 {
                add(makeDate(2, 23), local: "天皇誕生日", en: "The Emperor's Birthday", zhS: "天皇诞辰", zhT: "天皇誕辰")
            }
            let vernalDay = Int(floor(20.8431 + 0.242194 * Double(year - 1980) - floor(Double(year - 1980) / 4.0)))
            let autumnDay = Int(floor(23.2488 + 0.242194 * Double(year - 1980) - floor(Double(year - 1980) / 4.0)))
            add(makeDate(3, vernalDay), local: "春分の日", en: "Vernal Equinox Day", zhS: "春分之日", zhT: "春分之日")
            add(makeDate(4, 29), local: "昭和の日", en: "Shōwa Day", zhS: "昭和之日", zhT: "昭和之日")
            add(makeDate(5, 3), local: "憲法記念日", en: "Constitution Memorial Day", zhS: "宪法纪念日", zhT: "憲法紀念日")
            add(makeDate(5, 4), local: "みどりの日", en: "Greenery Day", zhS: "绿之日", zhT: "綠之日")
            add(makeDate(5, 5), local: "こどもの日", en: "Children's Day", zhS: "儿童节", zhT: "兒童節")
            add(nthWeekday(3, weekday: 2, month: 7), local: "海の日", en: "Marine Day", zhS: "海之日", zhT: "海之日")
            if year >= 2016 {
                add(makeDate(8, 11), local: "山の日", en: "Mountain Day", zhS: "山之日", zhT: "山之日")
            }
            add(nthWeekday(3, weekday: 2, month: 9), local: "敬老の日", en: "Respect for the Aged Day", zhS: "敬老之日", zhT: "敬老之日")
            add(makeDate(9, autumnDay), local: "秋分の日", en: "Autumnal Equinox Day", zhS: "秋分之日", zhT: "秋分之日")
            add(nthWeekday(2, weekday: 2, month: 10), local: "スポーツの日", en: "Sports Day", zhS: "体育之日", zhT: "體育之日")
            add(makeDate(11, 3), local: "文化の日", en: "Culture Day", zhS: "文化之日", zhT: "文化之日")
            add(makeDate(11, 23), local: "勤労感謝の日", en: "Labour Thanksgiving Day", zhS: "勤劳感谢日", zhT: "勤勞感謝日")

            // Japanese 振替休日 (Sunday holiday shifts to next non-holiday weekday)
            var occupied = Set(list.map(\.date))
            for item in list {
                let parts = item.date.split(separator: "-").compactMap { Int($0) }
                guard parts.count == 3, let d = makeDate(parts[1], parts[2]), cal.component(.weekday, from: d) == 1 else {
                    continue
                }
                var probe = d
                for _ in 0..<7 {
                    guard let next = cal.date(byAdding: .day, value: 1, to: probe) else { break }
                    let key = fmt(next)
                    if !occupied.contains(key) {
                        occupied.insert(key)
                        add(next, local: "振替休日", en: "Substitute Holiday", zhS: "补休假日", zhT: "補休假日")
                        break
                    }
                    probe = next
                }
            }

        case .gb:
            add(makeDate(1, 1), local: "New Year's Day", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            add(goodFriday, local: "Good Friday", en: "Good Friday", zhS: "耶稣受难日", zhT: "耶穌受難日")
            add(easterMonday, local: "Easter Monday", en: "Easter Monday", zhS: "复活节星期一", zhT: "復活節星期一")
            add(nthWeekday(1, weekday: 2, month: 5), local: "Early May Bank Holiday", en: "Early May Bank Holiday", zhS: "五月银行假日", zhT: "五月銀行假日")
            add(lastWeekday(2, month: 5), local: "Spring Bank Holiday", en: "Spring Bank Holiday", zhS: "春季银行假日", zhT: "春季銀行假日")
            add(lastWeekday(2, month: 8), local: "Summer Bank Holiday", en: "Summer Bank Holiday", zhS: "夏季银行假日", zhT: "夏季銀行假日")
            add(makeDate(12, 25), local: "Christmas Day", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")
            add(makeDate(12, 26), local: "Boxing Day", en: "Boxing Day", zhS: "节礼日", zhT: "節禮日")

        case .de:
            add(makeDate(1, 1), local: "Neujahr", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            add(goodFriday, local: "Karfreitag", en: "Good Friday", zhS: "耶稣受难日", zhT: "耶穌受難日")
            add(easterMonday, local: "Ostermontag", en: "Easter Monday", zhS: "复活节星期一", zhT: "復活節星期一")
            add(makeDate(5, 1), local: "Tag der Arbeit", en: "Labour Day", zhS: "劳动节", zhT: "勞動節")
            add(ascension, local: "Christi Himmelfahrt", en: "Ascension Day", zhS: "耶稣升天节", zhT: "耶穌升天節")
            add(whitMonday, local: "Pfingstmontag", en: "Whit Monday", zhS: "圣灵降临节星期一", zhT: "聖靈降臨節星期一")
            add(makeDate(10, 3), local: "Tag der Deutschen Einheit", en: "German Unity Day", zhS: "德国统一日", zhT: "德國統一日")
            add(makeDate(12, 25), local: "1. Weihnachtstag", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")
            add(makeDate(12, 26), local: "2. Weihnachtstag", en: "St. Stephen's Day", zhS: "节礼日", zhT: "節禮日")

        case .fr:
            add(makeDate(1, 1), local: "Jour de l'an", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            add(easterMonday, local: "Lundi de Pâques", en: "Easter Monday", zhS: "复活节星期一", zhT: "復活節星期一")
            add(makeDate(5, 1), local: "Fête du Travail", en: "Labour Day", zhS: "劳动节", zhT: "勞動節")
            add(makeDate(5, 8), local: "Victoire 1945", en: "Victory in Europe Day", zhS: "欧战胜利日", zhT: "歐戰勝利日")
            add(ascension, local: "Ascension", en: "Ascension Day", zhS: "耶稣升天节", zhT: "耶穌升天節")
            add(whitMonday, local: "Lundi de Pentecôte", en: "Whit Monday", zhS: "圣灵降临节星期一", zhT: "聖靈降臨節星期一")
            add(makeDate(7, 14), local: "Fête nationale", en: "Bastille Day", zhS: "法国国庆日", zhT: "法國國慶日")
            add(makeDate(8, 15), local: "Assomption", en: "Assumption Day", zhS: "圣母升天节", zhT: "聖母升天節")
            add(makeDate(11, 1), local: "Toussaint", en: "All Saints' Day", zhS: "诸圣节", zhT: "諸聖節")
            add(makeDate(11, 11), local: "Armistice 1918", en: "Armistice Day", zhS: "停战纪念日", zhT: "停戰紀念日")
            add(makeDate(12, 25), local: "Noël", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")

        case .es:
            add(makeDate(1, 1), local: "Año Nuevo", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            add(makeDate(1, 6), local: "Epifanía del Señor", en: "Epiphany", zhS: "主显节", zhT: "主顯節")
            add(goodFriday, local: "Viernes Santo", en: "Good Friday", zhS: "耶稣受难日", zhT: "耶穌受難日")
            add(makeDate(5, 1), local: "Fiesta del Trabajo", en: "Labour Day", zhS: "劳动节", zhT: "勞動節")
            add(makeDate(8, 15), local: "Asunción de la Virgen", en: "Assumption Day", zhS: "圣母升天节", zhT: "聖母升天節")
            add(makeDate(10, 12), local: "Fiesta Nacional de España", en: "National Day", zhS: "西班牙国庆日", zhT: "西班牙國慶日")
            add(makeDate(11, 1), local: "Todos los Santos", en: "All Saints' Day", zhS: "诸圣节", zhT: "諸聖節")
            add(makeDate(12, 6), local: "Día de la Constitución", en: "Constitution Day", zhS: "宪法日", zhT: "憲法日")
            add(makeDate(12, 8), local: "Inmaculada Concepción", en: "Immaculate Conception", zhS: "圣母无染原罪瞻礼", zhT: "聖母無染原罪瞻禮")
            add(makeDate(12, 25), local: "Navidad", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")

        case .pl:
            add(makeDate(1, 1), local: "Nowy Rok", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            add(makeDate(1, 6), local: "Święto Trzech Króli", en: "Epiphany", zhS: "主显节", zhT: "主顯節")
            add(easter, local: "Wielkanoc", en: "Easter Sunday", zhS: "复活节", zhT: "復活節")
            add(easterMonday, local: "Poniedziałek Wielkanocny", en: "Easter Monday", zhS: "复活节星期一", zhT: "復活節星期一")
            add(makeDate(5, 1), local: "Święto Pracy", en: "May Day", zhS: "劳动节", zhT: "勞動節")
            add(makeDate(5, 3), local: "Święto Narodowe Trzeciego Maja", en: "Constitution Day", zhS: "五三宪法日", zhT: "五三憲法日")
            add(corpusChristi, local: "Boże Ciało", en: "Corpus Christi", zhS: "基督圣体节", zhT: "基督聖體節")
            add(makeDate(8, 15), local: "Wniebowzięcie Najświętszej Maryi Panny", en: "Assumption Day", zhS: "圣母升天节", zhT: "聖母升天節")
            add(makeDate(11, 1), local: "Wszystkich Świętych", en: "All Saints' Day", zhS: "诸圣节", zhT: "諸聖節")
            add(makeDate(11, 11), local: "Narodowe Święto Niepodległości", en: "Independence Day", zhS: "波兰独立日", zhT: "波蘭獨立日")
            add(makeDate(12, 25), local: "Boże Narodzenie", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")
            add(makeDate(12, 26), local: "Drugi Dzień Bożego Narodzenia", en: "St. Stephen's Day", zhS: "节礼日", zhT: "節禮日")

        case .br:
            add(makeDate(1, 1), local: "Confraternização Universal", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            if let carnival = easter.flatMap({ cal.date(byAdding: .day, value: -47, to: $0) }) {
                add(carnival, local: "Carnaval", en: "Carnival", zhS: "狂欢节", zhT: "狂歡節")
            }
            add(goodFriday, local: "Sexta-feira Santa", en: "Good Friday", zhS: "耶稣受难日", zhT: "耶穌受難日")
            add(makeDate(4, 21), local: "Tiradentes", en: "Tiradentes", zhS: "蒂拉登特斯节", zhT: "蒂拉登特斯節")
            add(makeDate(5, 1), local: "Dia do Trabalhador", en: "Labour Day", zhS: "劳动节", zhT: "勞動節")
            add(makeDate(9, 7), local: "Dia da Independência", en: "Independence Day", zhS: "巴西独立日", zhT: "巴西獨立日")
            add(makeDate(10, 12), local: "Nossa Senhora Aparecida", en: "Our Lady of Aparecida", zhS: "阿帕雷西达圣母节", zhT: "阿帕雷西達聖母節")
            add(makeDate(11, 2), local: "Dia de Finados", en: "All Souls' Day", zhS: "追思已亡节", zhT: "追思已亡節")
            add(makeDate(11, 15), local: "Proclamação da República", en: "Republic Proclamation Day", zhS: "巴西共和国日", zhT: "巴西共和國日")
            add(makeDate(12, 25), local: "Natal", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")

        case .ca:
            add(makeDate(1, 1), local: "New Year's Day", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            add(goodFriday, local: "Good Friday", en: "Good Friday", zhS: "耶稣受难日", zhT: "耶穌受難日")
            if let may24 = makeDate(5, 24) {
                let wd = cal.component(.weekday, from: may24)
                let back = (wd - 2 + 7) % 7
                add(cal.date(byAdding: .day, value: -back, to: may24), local: "Victoria Day", en: "Victoria Day", zhS: "维多利亚日", zhT: "維多利亞日")
            }
            add(makeDate(7, 1), local: "Canada Day", en: "Canada Day", zhS: "加拿大国庆日", zhT: "加拿大國慶日")
            add(nthWeekday(1, weekday: 2, month: 9), local: "Labour Day", en: "Labour Day", zhS: "劳动节", zhT: "勞動節")
            add(nthWeekday(2, weekday: 2, month: 10), local: "Thanksgiving", en: "Thanksgiving", zhS: "感恩节", zhT: "感恩節")
            add(makeDate(11, 11), local: "Remembrance Day", en: "Remembrance Day", zhS: "阵亡将士纪念日", zhT: "陣亡將士紀念日")
            add(makeDate(12, 25), local: "Christmas Day", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")
            add(makeDate(12, 26), local: "Boxing Day", en: "Boxing Day", zhS: "节礼日", zhT: "節禮日")

        case .au:
            add(makeDate(1, 1), local: "New Year's Day", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            add(makeDate(1, 26), local: "Australia Day", en: "Australia Day", zhS: "澳大利亚日", zhT: "澳洲日")
            add(goodFriday, local: "Good Friday", en: "Good Friday", zhS: "耶稣受难日", zhT: "耶穌受難日")
            add(easterMonday, local: "Easter Monday", en: "Easter Monday", zhS: "复活节星期一", zhT: "復活節星期一")
            add(makeDate(4, 25), local: "Anzac Day", en: "Anzac Day", zhS: "澳新军团日", zhT: "澳新軍團日")
            add(makeDate(12, 25), local: "Christmas Day", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")
            add(makeDate(12, 26), local: "Boxing Day", en: "Boxing Day", zhS: "节礼日", zhT: "節禮日")

        case .ua:
            add(makeDate(1, 1), local: "Новий рік", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            add(makeDate(3, 8), local: "Міжнародний жіночий день", en: "International Women's Day", zhS: "国际妇女节", zhT: "國際婦女節")
            add(makeDate(5, 1), local: "День праці", en: "Labour Day", zhS: "劳动节", zhT: "勞動節")
            add(makeDate(6, 28), local: "День Конституції України", en: "Constitution Day", zhS: "宪法日", zhT: "憲法日")
            add(makeDate(8, 24), local: "День Незалежності України", en: "Independence Day", zhS: "乌克兰独立日", zhT: "烏克蘭獨立日")
            add(makeDate(10, 1), local: "День захисників і захисниць України", en: "Defenders Day", zhS: "保卫者日", zhT: "保衛者日")
            add(makeDate(12, 25), local: "Різдво Христове", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")

        case .ru:
            add(makeDate(1, 1), local: "Новый год", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            add(makeDate(1, 7), local: "Рождество Христово", en: "Orthodox Christmas", zhS: "东正教圣诞节", zhT: "東正教聖誕節")
            add(makeDate(2, 23), local: "День защитника Отечества", en: "Defender of the Fatherland Day", zhS: "祖国保卫者日", zhT: "祖國保衛者日")
            add(makeDate(3, 8), local: "Международный женский день", en: "International Women's Day", zhS: "国际妇女节", zhT: "國際婦女節")
            add(makeDate(5, 1), local: "Праздник Весны и Труда", en: "Labour Day", zhS: "劳动节", zhT: "勞動節")
            add(makeDate(5, 9), local: "День Победы", en: "Victory Day", zhS: "胜利日", zhT: "勝利日")
            add(makeDate(6, 12), local: "День России", en: "Russia Day", zhS: "俄罗斯日", zhT: "俄羅斯日")
            add(makeDate(11, 4), local: "День народного единства", en: "Unity Day", zhS: "民族统一日", zhT: "民族統一日")

        case .hk, .tw, .kr, .sg:
            var chineseCal = Calendar(identifier: .chinese)
            chineseCal.timeZone = TimeZone(secondsFromGMT: 0)!
            add(makeDate(1, 1), local: region == .kr ? "신정" : "元旦", en: "New Year's Day", zhS: "元旦", zhT: "元旦")
            if region == .hk || region == .sg {
                add(goodFriday, local: region == .sg ? "Good Friday" : "耶穌受難節", en: "Good Friday", zhS: "耶稣受难日", zhT: "耶穌受難節")
            }
            if region == .hk {
                add(easterMonday, local: "復活節星期一", en: "Easter Monday", zhS: "复活节星期一", zhT: "復活節星期一")
                add(makeDate(5, 1), local: "勞動節", en: "Labour Day", zhS: "劳动节", zhT: "勞動節")
                add(makeDate(7, 1), local: "香港特別行政區成立紀念日", en: "HKSAR Establishment Day", zhS: "香港回归纪念日", zhT: "香港特別行政區成立紀念日")
                add(makeDate(10, 1), local: "國慶日", en: "National Day", zhS: "国庆日", zhT: "國慶日")
                add(makeDate(12, 25), local: "聖誕節", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")
                add(makeDate(12, 26), local: "聖誕節後第一個周日", en: "Boxing Day", zhS: "节礼日", zhT: "聖誕節後第一個周日")
            } else if region == .tw {
                add(makeDate(2, 28), local: "和平紀念日", en: "Peace Memorial Day", zhS: "和平纪念日", zhT: "和平紀念日")
                add(makeDate(4, 4), local: "兒童節", en: "Children's Day", zhS: "儿童节", zhT: "兒童節")
                add(makeDate(5, 1), local: "勞動節", en: "Labor Day", zhS: "劳动节", zhT: "勞動節")
                add(makeDate(10, 10), local: "國慶日", en: "National Day", zhS: "国庆日", zhT: "國慶日")
            } else if region == .kr {
                add(makeDate(3, 1), local: "삼일절", en: "Independence Movement Day", zhS: "三一节", zhT: "三一節")
                add(makeDate(5, 5), local: "어린이날", en: "Children's Day", zhS: "儿童节", zhT: "兒童節")
                add(makeDate(6, 6), local: "현충일", en: "Memorial Day", zhS: "显忠日", zhT: "顯忠日")
                add(makeDate(8, 15), local: "광복절", en: "Liberation Day", zhS: "光复节", zhT: "光復節")
                add(makeDate(10, 3), local: "개천절", en: "National Foundation Day", zhS: "开天节", zhT: "開天節")
                add(makeDate(10, 9), local: "한글날", en: "Hangul Day", zhS: "韩文日", zhT: "韓文日")
                add(makeDate(12, 25), local: "성탄절", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")
            } else if region == .sg {
                add(makeDate(5, 1), local: "Labour Day", en: "Labour Day", zhS: "劳动节", zhT: "勞動節")
                add(makeDate(8, 9), local: "National Day", en: "National Day", zhS: "新加坡国庆日", zhT: "新加坡國慶日")
                add(makeDate(12, 25), local: "Christmas Day", en: "Christmas Day", zhS: "圣诞节", zhT: "聖誕節")
            }

            // Scan year for Lunar New Year (1-1..2/3), Dragon Boat (5-5), Mid-Autumn (8-15 / 8-16)
            if let jan1 = makeDate(1, 1) {
                for offset in 0..<366 {
                    guard let day = cal.date(byAdding: .day, value: offset, to: jan1),
                          cal.component(.year, from: day) == year else { continue }
                    let lc = chineseCal.dateComponents([.month, .day, .isLeapMonth], from: day)
                    guard !(lc.isLeapMonth ?? false) else { continue }
                    switch (lc.month, lc.day) {
                    case (1, 1):
                        let lnyLocal = region == .kr ? "설날" : (region == .sg ? "Chinese New Year" : "春節")
                        add(day, local: lnyLocal, en: "Lunar New Year", zhS: "春节", zhT: "春節")
                    case (1, 2):
                        let lny2Local = region == .kr ? "설날" : (region == .sg ? "Chinese New Year (Day 2)" : "農曆年初二")
                        add(day, local: lny2Local, en: "Lunar New Year (Day 2)", zhS: "农历年初二", zhT: "農曆年初二")
                    case (5, 5) where region == .hk || region == .tw:
                        add(day, local: "端午節", en: "Dragon Boat Festival", zhS: "端午节", zhT: "端午節")
                    case (8, 15) where region == .tw || region == .kr:
                        add(day, local: region == .kr ? "추석" : "中秋節", en: "Mid-Autumn Festival", zhS: "中秋节", zhT: "中秋節")
                    case (8, 16) where region == .hk:
                        add(day, local: "中秋節翌日", en: "Day following Mid-Autumn Festival", zhS: "中秋节翌日", zhT: "中秋節翌日")
                    default:
                        break
                    }
                }
            }

        case .system, .none, .cn:
            break
        }

        var map: [String: RegionalHolidayEntry] = [:]
        for item in list {
            map[item.date] = item
        }
        return map
    }

    private static func easterSunday(year: Int, calendar: Calendar) -> Date? {
        // Anonymous Gregorian computus algorithm
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))
    }

    private static let twNameTable: [String: (String, String, String)] = [
        "開國紀念日": ("开国纪念日", "開國紀念日", "Republic Day"),
        "和平紀念日": ("和平纪念日", "和平紀念日", "Peace Memorial Day"),
        "兒童節": ("儿童节", "兒童節", "Children's Day"),
        "民族掃墓節": ("清明节", "民族掃墓節", "Tomb Sweeping Day"),
        "清明節": ("清明节", "清明節", "Tomb Sweeping Day"),
        "兒童節及民族掃墓節": ("清明儿童节", "兒童節及民族掃墓節", "Children's & Tomb Sweeping Day"),
        "勞動節": ("劳动节", "勞動節", "Labor Day"),
        "端午節": ("端午节", "端午節", "Dragon Boat Festival"),
        "中秋節": ("中秋节", "中秋節", "Mid-Autumn Festival"),
        "孔子誕辰紀念日": ("教师节", "教師節", "Teachers' Day"),
        "孔子誕辰紀念日/教師節": ("教师节", "教師節", "Teachers' Day"),
        "教師節": ("教师节", "教師節", "Teachers' Day"),
        "國慶日": ("国庆日", "國慶日", "National Day"),
        "臺灣光復節": ("台湾光复节", "臺灣光復節", "Retrocession Day"),
        "臺灣光復暨金門古寧頭大捷紀念日": ("台湾光复节", "臺灣光復節", "Retrocession Day"),
        "行憲紀念日": ("行宪纪念日", "行憲紀念日", "Constitution Day"),
        "除夕": ("除夕", "除夕", "Lunar New Year's Eve"),
        "農曆除夕": ("除夕", "農曆除夕", "Lunar New Year's Eve"),
        "春節": ("春节", "春節", "Lunar New Year"),
        "小年夜": ("小年夜", "小年夜", "Little New Year's Eve")
    ]

    private static let englishToChineseHolidayMap: [String: (String, String)] = [
        "New Year's Day": ("元旦", "元旦"),
        "Martin Luther King, Jr. Day": ("马丁·路德·金日", "馬丁·路德·金日"),
        "Presidents Day": ("总统日", "總統日"),
        "Memorial Day": ("阵亡将士纪念日", "陣亡將士紀念日"),
        "Juneteenth": ("六月节", "六月節"),
        "Juneteenth National Independence Day": ("六月节", "六月節"),
        "Independence Day": ("独立日", "獨立日"),
        "Labour Day": ("劳动节", "勞動節"),
        "Labor Day": ("劳工节", "勞工節"),
        "Columbus Day": ("哥伦布日", "哥倫布日"),
        "Veterans Day": ("退伍军人节", "退伍軍人節"),
        "Thanksgiving Day": ("感恩节", "感恩節"),
        "Thanksgiving": ("感恩节", "感恩節"),
        "Christmas Day": ("圣诞节", "聖誕節"),
        "St. Stephen's Day": ("节礼日", "節禮日"),
        "Boxing Day": ("节礼日", "節禮日"),
        "Good Friday": ("耶稣受难日", "耶穌受難日"),
        "Easter Sunday": ("复活节", "復活節"),
        "Easter Monday": ("复活节星期一", "復活節星期一"),
        "Ascension Day": ("耶稣升天节", "耶穌升天節"),
        "Whit Monday": ("圣灵降临节星期一", "聖靈降臨節星期一"),
        "Corpus Christi": ("基督圣体节", "基督聖體節"),
        "German Unity Day": ("德国统一日", "德國統一日"),
        "Bastille Day": ("法国国庆日", "法國國慶日"),
        "Coming of Age Day": ("成人之日", "成人之日"),
        "Foundation Day": ("建国纪念日", "建國紀念日"),
        "The Emperor's Birthday": ("天皇诞辰", "天皇誕辰"),
        "Vernal Equinox Day": ("春分之日", "春分之日"),
        "Shōwa Day": ("昭和之日", "昭和之日"),
        "Constitution Memorial Day": ("宪法纪念日", "憲法紀念日"),
        "Greenery Day": ("绿之日", "綠之日"),
        "Children's Day": ("儿童节", "兒童節"),
        "Marine Day": ("海之日", "海之日"),
        "Mountain Day": ("山之日", "山之日"),
        "Respect for the Aged Day": ("敬老之日", "敬老之日"),
        "Autumnal Equinox Day": ("秋分之日", "秋分之日"),
        "Sports Day": ("体育之日", "體育之日"),
        "Culture Day": ("文化之日", "文化之日"),
        "Labour Thanksgiving Day": ("勤劳感谢日", "勤勞感謝日"),
        "Independence Movement Day": ("三一节", "三一節"),
        "Liberation Day": ("光复节", "光復節"),
        "National Foundation Day": ("开天节", "開天節"),
        "Hangul Day": ("韩文日", "韓文日"),
        "National Day": ("国庆日", "國慶日")
    ]

    private static func lookupChineseTranslation(englishName: String, region: HolidayRegion) -> (String, String)? {
        if region == .kr && englishName == "Memorial Day" {
            return ("显忠日", "顯忠日")
        }
        return englishToChineseHolidayMap[englishName]
    }
}
