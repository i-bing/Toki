import Foundation

public struct QuickEntryToken: Sendable, Equatable, Identifiable {
    public enum Kind: String, Sendable, Equatable {
        case date = "日期"
        case time = "时间"
        case duration = "时长"
        case allDay = "全天"
        case recurrence = "重复"
        case calendar = "日历"
        case reminderFlag = "待办"

        public func localizedLabel(in strings: L10nStrings) -> String {
            switch self {
            case .date: return strings.tokenDate
            case .time: return strings.tokenTime
            case .duration: return strings.tokenDuration
            case .allDay: return strings.allDay
            case .recurrence: return strings.repeatLabel
            case .calendar: return strings.tokenCalendar
            case .reminderFlag: return strings.reminderShort
            }
        }
    }

    public var id: String { "\(kind.rawValue)-\(matchedText)-\(lowerBoundOffset)" }
    public let kind: Kind
    public let matchedText: String
    public let displayValue: String
    public let lowerBoundOffset: Int
}

public struct QuickEntryParseResult: Sendable, Equatable {
    public let cleanTitle: String
    public let startDate: Date
    public let endDate: Date
    public let isAllDay: Bool
    public let isReminder: Bool
    public let recurrenceOption: EventRecurrenceRuleOption
    public let matchedCalendar: CalendarSourceInfo?
    public let tokens: [QuickEntryToken]

    public var hasRecognizedInstructions: Bool {
        !tokens.isEmpty
    }
}

public enum QuickEntryParser {
    public static func parse(
        input: String,
        referenceDate: Date = Date(),
        selectedDate: Date? = nil,
        defaultDurationMinutes: Int = 60,
        availableCalendars: [CalendarSourceInfo] = [],
        timeZone: TimeZone = .current,
        language: ResolvedLanguage = .zhHans
    ) -> QuickEntryParseResult {
        let l10n = L10n.strings(for: language)
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        cal.firstWeekday = 2 // Monday-based week logic for "本周/下周"

        let baseDay = cal.startOfDay(for: selectedDate ?? referenceDate)
        let nowComps = cal.dateComponents([.hour, .minute], from: referenceDate)
        let defaultHour = min((nowComps.hour ?? 9) + 1, 23)

        let working = input
        var removedRanges: [Range<String.Index>] = []
        var tokens: [QuickEntryToken] = []

        var targetDay: Date = baseDay
        var hasExplicitDate = false

        var startHour: Int = defaultHour
        var startMinute: Int = 0
        var endHour: Int? = nil
        var endMinute: Int? = nil
        var hasExplicitTime = false

        var durationMinutes: Int = max(defaultDurationMinutes, 15)
        var hasExplicitDuration = false
        var isAllDay = false
        var isReminder = false
        var recurrenceOption: EventRecurrenceRuleOption = .none
        var matchedCalendar: CalendarSourceInfo? = nil

        func overlapsExisting(_ range: Range<String.Index>) -> Bool {
            removedRanges.contains { $0.overlaps(range) }
        }

        func recordToken(kind: QuickEntryToken.Kind, range: Range<String.Index>, display: String) {
            let offset = working.distance(from: working.startIndex, to: range.lowerBound)
            tokens.append(
                QuickEntryToken(
                    kind: kind,
                    matchedText: String(working[range]),
                    displayValue: display,
                    lowerBoundOffset: offset
                )
            )
            removedRanges.append(range)
        }

        // 1. Reminder flag: `!提醒`, `!待办`, `!todo`, `!reminder`
        if let match = firstMatch(pattern: #"(?:^|\s)(!(?:提醒|待办|todo|reminder))(?=\s|$)"#, in: working, captureGroup: 1),
           !overlapsExisting(match) {
            isReminder = true
            recordToken(kind: .reminderFlag, range: match, display: l10n.reminderSegment)
        }

        // 2. Calendar selector: `/工作` or `/sport`
        if let fullMatch = firstMatch(pattern: #"(?:^|\s)(/([^\s/]+))(?=\s|$)"#, in: working, captureGroup: 1),
           !overlapsExisting(fullMatch) {
            let query = String(working[fullMatch].dropFirst()).lowercased()
            let pool = availableCalendars.filter { isReminder ? $0.isReminderList : !$0.isReminderList }
            let searchSet = pool.isEmpty ? availableCalendars : pool
            let found = searchSet.first(where: { $0.title.lowercased() == query })
                ?? searchSet.first(where: { $0.title.lowercased().hasPrefix(query) })
                ?? searchSet.first(where: { $0.title.lowercased().contains(query) })
            if let found {
                matchedCalendar = found
                recordToken(kind: .calendar, range: fullMatch, display: found.title)
            } else if availableCalendars.isEmpty {
                recordToken(kind: .calendar, range: fullMatch, display: query)
            }
        }

        // 3. All-day flag: `全天`, `整天`, `all day`, `full day`
        if let match = firstMatch(pattern: #"(?:^|\s)(全天|整天|all\s+day|full\s+day)(?=\s|$)"#, in: working, captureGroup: 1, caseInsensitive: true),
           !overlapsExisting(match) {
            isAllDay = true
            recordToken(kind: .allDay, range: match, display: l10n.allDay)
        }

        // 3b. Recurrence rule (`每天`, `每个工作日`, `每周三`, `每两周`, `每月`, `每年`, `every Monday`, `daily`, `weekly`, etc.)
        let refDay = cal.startOfDay(for: referenceDate)
        if let match = firstMatch(
            pattern: #"(?:^|\s)(每个?工作日|每两周|隔周|每天|每日|每月|每年|每(?:周|星期|礼拜)[一二三四五六日天]?|every\s+other\s+week|every\s+2\s+weeks|every\s+weekday|every\s+day|every\s+month|every\s+year|every\s+(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday|mon|tue|wed|thu|fri|sat|sun|week)|weekdays|biweekly|daily|weekly|monthly|yearly|annually)(?=\s|$)"#,
            in: working,
            captureGroup: 1,
            caseInsensitive: true
        ), !overlapsExisting(match) {
            let rawRec = String(working[match])
            let normRec = rawRec.lowercased().replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            if normRec.contains("工作日") || normRec.contains("weekday") {
                recurrenceOption = .weekdays
            } else if normRec.contains("两周") || normRec.contains("隔周") || normRec.contains("other week") || normRec.contains("2 weeks") || normRec == "biweekly" {
                recurrenceOption = .biweekly
            } else if rawRec == "每天" || rawRec == "每日" || normRec == "daily" || normRec == "every day" {
                recurrenceOption = .daily
            } else if rawRec == "每月" || normRec == "monthly" || normRec == "every month" {
                recurrenceOption = .monthly
            } else if rawRec == "每年" || normRec == "yearly" || normRec == "annually" || normRec == "every year" {
                recurrenceOption = .yearly
            } else {
                recurrenceOption = .weekly
                // If a specific weekday is attached (`每周三` / `每周天` or `every Friday`), align start date to that weekday
                if let lastChar = rawRec.last, let iso = chineseWeekdayIndex(lastChar),
                   let resolved = resolveWeekday(isoTarget: iso, isNextWeek: false, from: refDay, calendar: cal) {
                    targetDay = resolved
                    hasExplicitDate = true
                } else if normRec.hasPrefix("every "),
                          normRec != "every week",
                          let resolved = resolveEnglishDatePhrase("this " + String(normRec.dropFirst(6)), from: refDay, calendar: cal) {
                    targetDay = resolved
                    hasExplicitDate = true
                }
            }
            recordToken(
                kind: .recurrence,
                range: match,
                display: L10n.recurrenceLabel(recurrenceOption, language: language)
            )
        }

        // 4. Date parsing (Chinese + English)

        // 4a. Explicit YYYY-MM-DD or YYYY/MM/DD or (YYYY年)?M月D日
        if let match = firstMatch(
            pattern: #"(?:(20\d{2})[-/年])?(1[0-2]|0?[1-9])(?:[-/](3[01]|[12]\d|0?[1-9])(?=\s|$)|月(3[01]|[12]\d|0?[1-9])[日号]?)"#,
            in: working
        ), !overlapsExisting(match) {
            let raw = String(working[match])
            if let parsed = parseExplicitMonthDay(raw, referenceDate: referenceDate, calendar: cal) {
                targetDay = parsed
                hasExplicitDate = true
                recordToken(kind: .date, range: match, display: formatShortDate(parsed, language: language, timeZone: timeZone))
            }
        }

        // 4b. Relative Chinese day keywords (`大后天`, `后天`, `明天`, `今天`, `昨天`, `N天后`)
        if !hasExplicitDate,
           let match = firstMatch(pattern: #"(大后天|后天|明天|明日|今天|今日|昨天|\d+\s*天后)"#, in: working),
           !overlapsExisting(match) {
            let word = String(working[match])
            var delta = 0
            switch word {
            case "昨天": delta = -1
            case "今天", "今日": delta = 0
            case "明天", "明日": delta = 1
            case "后天": delta = 2
            case "大后天": delta = 3
            default:
                let digits = word.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
                delta = Int(digits) ?? 0
            }
            if let d = cal.date(byAdding: .day, value: delta, to: refDay) {
                targetDay = d
                hasExplicitDate = true
                recordToken(kind: .date, range: match, display: formatShortDate(d, language: language, timeZone: timeZone))
            }
        }

        // 4c. Chinese weekdays (`周五`, `下周三`, `本周一`, `星期天`)
        if !hasExplicitDate,
           let match = firstMatch(pattern: #"(下周|本周|这周)?(?:周|星期|礼拜)([一二三四五六日天])"#, in: working),
           !overlapsExisting(match) {
            let tokenText = String(working[match])
            let isNextWeek = tokenText.hasPrefix("下周")
            if let lastChar = tokenText.last, let isoTarget = chineseWeekdayIndex(lastChar) {
                if let resolved = resolveWeekday(isoTarget: isoTarget, isNextWeek: isNextWeek, from: refDay, calendar: cal) {
                    targetDay = resolved
                    hasExplicitDate = true
                    recordToken(kind: .date, range: match, display: formatShortDate(resolved, language: language, timeZone: timeZone))
                }
            }
        }

        // 4d. English relative dates (`today`, `tomorrow`, `tmr`, `in N days`, `in a week`, `next Friday`, `on Monday`)
        if !hasExplicitDate,
           let match = firstMatch(
            pattern: #"\b(today|tomorrow|tmr|yesterday|in\s+a\s+week|in\s+\d+\s+days?|(?:next|this|on)\s+(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday|mon|tue|wed|thu|fri|sat|sun))\b"#,
            in: working,
            caseInsensitive: true
           ), !overlapsExisting(match) {
            let phrase = String(working[match]).lowercased().replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            if let resolved = resolveEnglishDatePhrase(phrase, from: refDay, calendar: cal) {
                targetDay = resolved
                hasExplicitDate = true
                recordToken(kind: .date, range: match, display: formatShortDate(resolved, language: language, timeZone: timeZone))
            }
        }

        // 5. Time range & start time parsing
        // 5a. Explicit numeric or Chinese time range: `(下午)?14:00-15:30`, `下午2点半到4点`, `from 10 to 12`, `from 2pm to 3:30pm`
        if !isAllDay,
           let match = firstMatch(
            pattern: #"(?:from\s+|从\s*)?(凌晨|早上|上午|中午|下午|傍晚|晚上)?\s*(\d{1,2})(?:[:：](\d{2})|点(?:(半)|(\d{1,2})分?)?)?\s*(am|pm)?\s*(?:[-~～至到]|to|until)\s*(凌晨|早上|上午|中午|下午|傍晚|晚上)?\s*(\d{1,2})(?:[:：](\d{2})|点(?:(半)|(\d{1,2})分?)?)?\s*(am|pm)?"#,
            in: working,
            caseInsensitive: true
           ), !overlapsExisting(match) {
            let snippet = String(working[match])
            // Guard against matching plain numbers like "1-2" without time cue unless `:` or `点` or `from` or `am/pm` is present
            if snippet.contains(":") || snippet.contains("：") || snippet.contains("点")
                || snippet.lowercased().contains("from") || snippet.lowercased().contains("am") || snippet.lowercased().contains("pm") {
                if let (sh, sm, eh, em) = parseTimeRangeSnippet(snippet) {
                    startHour = sh
                    startMinute = sm
                    endHour = eh
                    endMinute = em
                    hasExplicitTime = true
                    recordToken(
                        kind: .time,
                        range: match,
                        display: String(format: "%02d:%02d-%02d:%02d", sh, sm, eh, em)
                    )
                }
            }
        }

        // 5b. Single start time: `下午3点半`, `14:30`, `at 2pm`, `at 14`, `at noon`, `早上9点`
        if !isAllDay && !hasExplicitTime {
            if let match = firstMatch(pattern: #"\bat\s+noon\b|中午12点"#, in: working, caseInsensitive: true),
               !overlapsExisting(match) {
                startHour = 12
                startMinute = 0
                hasExplicitTime = true
                recordToken(kind: .time, range: match, display: "12:00")
            } else if let match = firstMatch(
                pattern: #"(?:(?:\bat\s+)|(凌晨|早上|上午|中午|下午|傍晚|晚上)\s*)?(\d{1,2})(?:[:：](\d{2})|点(?:(半)|(\d{1,2})分?)?|\s*(am|pm))(?:\s*(am|pm))?"#,
                in: working,
                caseInsensitive: true
            ), !overlapsExisting(match) {
                let snippet = String(working[match])
                if let (sh, sm) = parseSingleTimeSnippet(snippet) {
                    startHour = sh
                    startMinute = sm
                    hasExplicitTime = true
                    recordToken(kind: .time, range: match, display: String(format: "%02d:%02d", sh, sm))
                }
            } else if let match = firstMatch(
                pattern: #"\bat\s+(2[0-3]|[01]?\d)\b"#,
                in: working,
                caseInsensitive: true
            ), !overlapsExisting(match) {
                let digits = String(working[match]).components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
                if let h = Int(digits) {
                    startHour = h
                    startMinute = 0
                    hasExplicitTime = true
                    recordToken(kind: .time, range: match, display: String(format: "%02d:00", h))
                }
            }
        }

        // 6. Duration parsing: `1.5小时`, `2小时`, `45分钟`, `半小时`, `for 30 minutes`, `for 2h`
        if !isAllDay && endHour == nil {
            if let match = firstMatch(pattern: #"(?:持续|时长)?半个?小时"#, in: working),
               !overlapsExisting(match) {
                durationMinutes = 30
                hasExplicitDuration = true
                recordToken(kind: .duration, range: match, display: L10n.formatDuration(minutes: 30, language: language))
            } else if let match = firstMatch(
                pattern: #"(?:for\s+|持续\s*|时长\s*)?(\d+(?:\.\d+)?)\s*(?:个?(?:小时|钟头)|hours?|hrs?|h\b)|(for\s+|持续\s*|时长\s*)?(\d+)\s*(?:分钟|mins?|minutes?|m\b)"#,
                in: working,
                caseInsensitive: true
            ), !overlapsExisting(match) {
                let snippet = String(working[match]).lowercased()
                let numStr = snippet.replacingOccurrences(
                    of: #"[^0-9.]"#,
                    with: "",
                    options: .regularExpression
                )
                if let val = Double(numStr), val > 0 {
                    if snippet.contains("小时") || snippet.contains("钟头") || snippet.contains("h") {
                        durationMinutes = max(Int(round(val * 60.0)), 5)
                    } else {
                        durationMinutes = max(Int(round(val)), 5)
                    }
                    hasExplicitDuration = true
                    recordToken(kind: .duration, range: match, display: L10n.formatDuration(minutes: durationMinutes, language: language))
                }
            }
        }

        // Build final start & end Date
        let computedStart: Date
        let computedEnd: Date

        if isAllDay {
            computedStart = targetDay
            computedEnd = cal.date(byAdding: .day, value: 1, to: targetDay)?.addingTimeInterval(-1) ?? targetDay
        } else {
            var sComps = cal.dateComponents([.year, .month, .day], from: targetDay)
            sComps.hour = startHour
            sComps.minute = startMinute
            sComps.second = 0
            computedStart = cal.date(from: sComps) ?? targetDay

            if let eh = endHour, let em = endMinute {
                var eComps = sComps
                eComps.hour = eh
                eComps.minute = em
                var candidateEnd = cal.date(from: eComps) ?? computedStart.addingTimeInterval(Double(durationMinutes * 60))
                if candidateEnd <= computedStart {
                    candidateEnd = cal.date(byAdding: .day, value: 1, to: candidateEnd) ?? candidateEnd
                }
                computedEnd = candidateEnd
            } else {
                let mins = hasExplicitDuration ? durationMinutes : max(defaultDurationMinutes, 15)
                computedEnd = computedStart.addingTimeInterval(Double(mins * 60))
            }
        }

        // Strip matched token ranges in reverse order to preserve clean event title
        var stripped = working
        for range in removedRanges.sorted(by: { $0.lowerBound > $1.lowerBound }) {
            stripped.replaceSubrange(range, with: " ")
        }
        let cleaned = stripped
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let finalTitle = cleaned.isEmpty ? input.trimmingCharacters(in: .whitespacesAndNewlines) : cleaned
        let sortedTokens = tokens.sorted { $0.lowerBoundOffset < $1.lowerBoundOffset }

        return QuickEntryParseResult(
            cleanTitle: finalTitle,
            startDate: computedStart,
            endDate: computedEnd,
            isAllDay: isAllDay,
            isReminder: isReminder,
            recurrenceOption: recurrenceOption,
            matchedCalendar: matchedCalendar,
            tokens: sortedTokens
        )
    }

    // MARK: - Private Regex & Date/Time Helpers

    private static func firstMatch(
        pattern: String,
        in text: String,
        captureGroup: Int = 0,
        caseInsensitive: Bool = false
    ) -> Range<String.Index>? {
        let opts: NSRegularExpression.Options = caseInsensitive ? [.caseInsensitive] : []
        guard let regex = try? NSRegularExpression(pattern: pattern, options: opts) else { return nil }
        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, options: [], range: nsRange) else { return nil }
        let targetRange = captureGroup < match.numberOfRanges ? match.range(at: captureGroup) : match.range
        return Range(targetRange, in: text)
    }

    private static func parseExplicitMonthDay(_ raw: String, referenceDate: Date, calendar: Calendar) -> Date? {
        let numbers = raw
            .components(separatedBy: CharacterSet.decimalDigits.inverted)
            .filter { !$0.isEmpty }
            .compactMap(Int.init)

        let refYear = calendar.component(.year, from: referenceDate)
        let year: Int
        let month: Int
        let day: Int

        if numbers.count >= 3 && numbers[0] >= 2000 {
            year = numbers[0]
            month = numbers[1]
            day = numbers[2]
        } else if numbers.count >= 2 {
            year = refYear
            month = numbers[0]
            day = numbers[1]
        } else {
            return nil
        }

        return calendar.date(from: DateComponents(year: year, month: month, day: day))
    }

    private static func chineseWeekdayIndex(_ ch: Character) -> Int? {
        // Returns ISO weekday: Mon = 1 ... Sun = 7
        switch ch {
        case "一": return 1
        case "二": return 2
        case "三": return 3
        case "四": return 4
        case "五": return 5
        case "六": return 6
        case "日", "天": return 7
        default: return nil
        }
    }

    private static func resolveWeekday(
        isoTarget: Int,
        isNextWeek: Bool,
        from refDay: Date,
        calendar: Calendar
    ) -> Date? {
        // Gregorian weekday: Sun = 1, Mon = 2 ... Sat = 7 -> convert to ISO Mon = 1 ... Sun = 7
        let gregWeekday = calendar.component(.weekday, from: refDay)
        let currentISO = gregWeekday == 1 ? 7 : (gregWeekday - 1)

        if isNextWeek {
            let daysToNextMonday = (8 - currentISO)
            let totalDelta = daysToNextMonday + (isoTarget - 1)
            return calendar.date(byAdding: .day, value: totalDelta, to: refDay)
        } else {
            var delta = isoTarget - currentISO
            if delta < 0 { delta += 7 }
            return calendar.date(byAdding: .day, value: delta, to: refDay)
        }
    }

    private static func resolveEnglishDatePhrase(_ phrase: String, from refDay: Date, calendar: Calendar) -> Date? {
        if phrase == "today" { return refDay }
        if phrase == "tomorrow" || phrase == "tmr" { return calendar.date(byAdding: .day, value: 1, to: refDay) }
        if phrase == "yesterday" { return calendar.date(byAdding: .day, value: -1, to: refDay) }
        if phrase == "in a week" { return calendar.date(byAdding: .day, value: 7, to: refDay) }

        if phrase.hasPrefix("in ") {
            let digits = phrase.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
            if let d = Int(digits) {
                return calendar.date(byAdding: .day, value: d, to: refDay)
            }
        }

        let weekdayMap: [(String, Int)] = [
            ("mon", 1), ("tue", 2), ("wed", 3), ("thu", 4),
            ("fri", 5), ("sat", 6), ("sun", 7)
        ]
        for (prefix, iso) in weekdayMap where phrase.contains(prefix) {
            let gregWeekday = calendar.component(.weekday, from: refDay)
            let currentISO = gregWeekday == 1 ? 7 : (gregWeekday - 1)
            var delta = iso - currentISO
            if phrase.hasPrefix("next ") {
                if delta <= 0 { delta += 7 }
            } else {
                if delta < 0 { delta += 7 }
            }
            return calendar.date(byAdding: .day, value: delta, to: refDay)
        }

        return nil
    }

    private static func parseTimeRangeSnippet(_ raw: String) -> (Int, Int, Int, Int)? {
        let pattern = #"^(?:from\s+|从\s*)?(凌晨|早上|上午|中午|下午|傍晚|晚上)?\s*(\d{1,2})(?:[:：](\d{2})|点(?:(半)|(\d{1,2})分?)?)?\s*(am|pm)?\s*(?:[-~～至到]|to|until)\s*(凌晨|早上|上午|中午|下午|傍晚|晚上)?\s*(\d{1,2})(?:[:：](\d{2})|点(?:(半)|(\d{1,2})分?)?)?\s*(am|pm)?$"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespaces)
        let nsRange = NSRange(trimmed.startIndex..<trimmed.endIndex, in: trimmed)
        guard let match = regex.firstMatch(in: trimmed, options: [], range: nsRange) else { return nil }

        func group(_ idx: Int) -> String? {
            let r = match.range(at: idx)
            guard r.location != NSNotFound, let sr = Range(r, in: trimmed) else { return nil }
            return String(trimmed[sr])
        }

        guard let shRaw = group(2).flatMap(Int.init),
              let ehRaw = group(8).flatMap(Int.init) else { return nil }

        let sMeridiem = group(1) ?? group(6)
        let sm = group(3).flatMap(Int.init) ?? (group(4) != nil ? 30 : (group(5).flatMap(Int.init) ?? 0))
        let sh = normalizeHour(shRaw, meridiemHint: sMeridiem)

        // Inherit afternoon context when user writes "下午2点到4点" or "from 2 to 4pm"
        let eMeridiem = group(7) ?? group(12) ?? (ehRaw <= 12 && sh >= 12 && ehRaw < (sh - 12 == 0 ? 12 : sh) ? "下午" : nil)
        let em = group(9).flatMap(Int.init) ?? (group(10) != nil ? 30 : (group(11).flatMap(Int.init) ?? 0))
        var eh = normalizeHour(ehRaw, meridiemHint: eMeridiem)
        if eh < sh && eh <= 12 && group(7) == nil && group(12) == nil {
            eh += 12
        }

        guard (0...23).contains(sh), (0...59).contains(sm), (0...23).contains(eh), (0...59).contains(em) else {
            return nil
        }
        return (sh, sm, eh, em)
    }

    private static func parseSingleTimeSnippet(_ raw: String) -> (Int, Int)? {
        let pattern = #"^(?:\bat\s+)?(凌晨|早上|上午|中午|下午|傍晚|晚上)?\s*(\d{1,2})(?:[:：](\d{2})|点(?:(半)|(\d{1,2})分?)?)?\s*(am|pm)?$"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespaces)
        let nsRange = NSRange(trimmed.startIndex..<trimmed.endIndex, in: trimmed)
        guard let match = regex.firstMatch(in: trimmed, options: [], range: nsRange) else { return nil }

        func group(_ idx: Int) -> String? {
            let r = match.range(at: idx)
            guard r.location != NSNotFound, let sr = Range(r, in: trimmed) else { return nil }
            return String(trimmed[sr])
        }

        guard let hRaw = group(2).flatMap(Int.init) else { return nil }
        let meridiem = group(1) ?? group(6)
        let m = group(3).flatMap(Int.init) ?? (group(4) != nil ? 30 : (group(5).flatMap(Int.init) ?? 0))
        let h = normalizeHour(hRaw, meridiemHint: meridiem)

        guard (0...23).contains(h), (0...59).contains(m) else { return nil }
        return (h, m)
    }

    private static func normalizeHour(_ hour: Int, meridiemHint: String?) -> Int {
        guard let hint = meridiemHint?.lowercased() else { return hour }
        switch hint {
        case "pm", "下午", "傍晚", "晚上":
            return hour < 12 ? hour + 12 : hour
        case "中午":
            return hour < 11 ? hour + 12 : hour
        case "am", "凌晨", "早上", "上午":
            return hour == 12 ? 0 : hour
        default:
            return hour
        }
    }

    private static func formatShortDate(_ date: Date, language: ResolvedLanguage, timeZone: TimeZone) -> String {
        L10n.formatShortMonthDay(date, language: language, timeZone: timeZone)
    }
}
