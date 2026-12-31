import Foundation

public struct MenuBarClockConfig: Sendable, Equatable {
    public var useCustomFormat: Bool
    public var customFormat: String
    public var showDate: Bool
    public var showWeekday: Bool
    public var use24Hour: Bool
    public var showAMPM: Bool
    public var showSeconds: Bool
    public var showNextEvent: Bool
    public var nextEventMaxLength: Int
    public var localeIdentifier: String

    public init(
        useCustomFormat: Bool = false,
        customFormat: String = "MM月dd日 EEE HH:mm",
        showDate: Bool = true,
        showWeekday: Bool = true,
        use24Hour: Bool = true,
        showAMPM: Bool = false,
        showSeconds: Bool = false,
        showNextEvent: Bool = true,
        nextEventMaxLength: Int = 14,
        localeIdentifier: String = "zh_CN"
    ) {
        self.useCustomFormat = useCustomFormat
        self.customFormat = customFormat
        self.showDate = showDate
        self.showWeekday = showWeekday
        self.use24Hour = use24Hour
        self.showAMPM = showAMPM
        self.showSeconds = showSeconds
        self.showNextEvent = showNextEvent
        self.nextEventMaxLength = nextEventMaxLength
        self.localeIdentifier = localeIdentifier
    }

    public var requiresPerSecondTick: Bool {
        if useCustomFormat {
            // Ignore quoted literals before checking for 's'
            let stripped = Self.stripSingleQuotedLiterals(customFormat)
            return stripped.contains("s")
        }
        return showSeconds
    }

    private static func stripSingleQuotedLiterals(_ format: String) -> String {
        var result = ""
        var inQuotes = false
        for ch in format {
            if ch == "'" {
                inQuotes.toggle()
            } else if !inQuotes {
                result.append(ch)
            }
        }
        return result
    }
}

public enum MenuBarFormatRenderer {
    // Matches patterns like `HH:mm@GMT+2`, `HH:mm@UTC`, `HH:mm@Asia/Tokyo`
    private static let timezoneTokenRegex: NSRegularExpression? = {
        let pattern = #"([A-Za-z0-9:\-\/.]+?)@([A-Za-z0-9_+\-:\/]+)"#
        return try? NSRegularExpression(pattern: pattern, options: [])
    }()

    public static func renderClock(
        now: Date,
        config: MenuBarClockConfig,
        defaultTimeZone: TimeZone = .current
    ) -> String {
        let locale = Locale(identifier: config.localeIdentifier)
        if config.useCustomFormat {
            let trimmed = config.customFormat.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                return renderCustomMultiZone(
                    format: trimmed,
                    now: now,
                    locale: locale,
                    defaultTimeZone: defaultTimeZone
                )
            }
        }

        return renderToggleClock(
            now: now,
            config: config,
            locale: locale,
            timeZone: defaultTimeZone
        )
    }

    public static func renderNextEventSuffix(
        items: [AgendaItem],
        now: Date,
        maxTitleLength: Int = 14,
        language: ResolvedLanguage = .zhHans
    ) -> String? {
        // Find ongoing event or next non-all-day event starting within 12 hours
        let candidates = items
            .filter { !$0.isAllDay && !$0.isCompletedReminder }
            .sorted { $0.startDate < $1.startDate }

        if let ongoing = candidates.first(where: { $0.isOngoing(at: now) }) {
            let remaining = max(Int(ceil(ongoing.endDate.timeIntervalSince(now) / 60.0)), 1)
            let title = truncate(ongoing.title, maxLength: maxTitleLength)
            return L10n.formatNextEventCountdown(title: title, minutes: remaining, isOngoing: true, language: language)
        }

        let horizon = now.addingTimeInterval(12 * 3600)
        if let upcoming = candidates.first(where: { $0.startDate > now && $0.startDate <= horizon }) {
            let mins = max(upcoming.minutesUntilStart(from: now), 1)
            let title = truncate(upcoming.title, maxLength: maxTitleLength)
            return L10n.formatNextEventCountdown(title: title, minutes: mins, isOngoing: false, language: language)
        }

        return nil
    }

    public static func renderCustomMultiZone(
        format: String,
        now: Date,
        locale: Locale = Locale(identifier: "zh_CN"),
        defaultTimeZone: TimeZone = .current
    ) -> String {
        // Split by `|` segments so Calendr syntax `HH:mm | HH:mm@GMT+2 'LT' | HH:mm@UTC 'UTC'` works naturally
        if format.contains("|") {
            let segments = format.components(separatedBy: "|")
            return segments.map { segment in
                let leadingSpace = segment.hasPrefix(" ") ? " " : ""
                let trailingSpace = segment.hasSuffix(" ") ? " " : ""
                let core = segment.trimmingCharacters(in: .whitespaces)
                let rendered = renderSingleSegment(
                    core,
                    now: now,
                    locale: locale,
                    defaultTimeZone: defaultTimeZone
                )
                return "\(leadingSpace)\(rendered)\(trailingSpace)"
            }.joined(separator: "|")
        }

        return renderSingleSegment(format, now: now, locale: locale, defaultTimeZone: defaultTimeZone)
    }

    private static func renderSingleSegment(
        _ segment: String,
        now: Date,
        locale: Locale,
        defaultTimeZone: TimeZone
    ) -> String {
        guard segment.contains("@"), let regex = timezoneTokenRegex else {
            return formatWithDateFormatter(pattern: segment, date: now, locale: locale, timeZone: defaultTimeZone)
        }

        let nsRange = NSRange(segment.startIndex..<segment.endIndex, in: segment)
        guard let match = regex.firstMatch(in: segment, options: [], range: nsRange),
              let fullRange = Range(match.range, in: segment),
              let patternRange = Range(match.range(at: 1), in: segment),
              let tzRange = Range(match.range(at: 2), in: segment) else {
            return formatWithDateFormatter(pattern: segment, date: now, locale: locale, timeZone: defaultTimeZone)
        }

        let tzSpec = String(segment[tzRange])
        let targetTZ = parseTimeZone(tzSpec) ?? defaultTimeZone
        let subPattern = String(segment[patternRange])

        // Replace `HH:mm@GMT+2` with `'renderedTime'` literal so surrounding literals/patterns render cleanly
        let subRendered = formatWithDateFormatter(pattern: subPattern, date: now, locale: locale, timeZone: targetTZ)
        let escapedSub = subRendered.replacingOccurrences(of: "'", with: "''")
        var rewritten = segment
        rewritten.replaceSubrange(fullRange, with: "'\(escapedSub)'")

        return formatWithDateFormatter(pattern: rewritten, date: now, locale: locale, timeZone: targetTZ)
    }

    public static func parseTimeZone(_ raw: String) -> TimeZone? {
        let upper = raw.uppercased()
        if upper == "UTC" || upper == "GMT" || upper == "Z" {
            return TimeZone(secondsFromGMT: 0)
        }

        if upper.hasPrefix("GMT") || upper.hasPrefix("UTC") {
            let offsetPart = String(upper.dropFirst(3))
            if offsetPart.isEmpty { return TimeZone(secondsFromGMT: 0) }
            let sign: Int = offsetPart.hasPrefix("-") ? -1 : 1
            let digits = offsetPart.trimmingCharacters(in: CharacterSet(charactersIn: "+-"))
            let parts = digits.split(separator: ":")
            if parts.count == 1, let hours = Int(parts[0]) {
                return TimeZone(secondsFromGMT: sign * hours * 3600)
            } else if parts.count == 2, let hours = Int(parts[0]), let mins = Int(parts[1]) {
                return TimeZone(secondsFromGMT: sign * (hours * 3600 + mins * 60))
            }
        }

        if let byID = TimeZone(identifier: raw) {
            return byID
        }
        if let byAbbrev = TimeZone(abbreviation: upper) {
            return byAbbrev
        }
        return nil
    }

    private static func renderToggleClock(
        now: Date,
        config: MenuBarClockConfig,
        locale: Locale,
        timeZone: TimeZone
    ) -> String {
        var parts: [String] = []
        if config.showDate {
            let datePattern = DateFormatter.dateFormat(fromTemplate: "MMMd", options: 0, locale: locale) ?? "MMM d"
            parts.append(formatWithDateFormatter(pattern: datePattern, date: now, locale: locale, timeZone: timeZone))
        }
        if config.showWeekday {
            parts.append(formatWithDateFormatter(pattern: "EEE", date: now, locale: locale, timeZone: timeZone))
        }

        parts.append(
            L10n.formatClockTime(
                now,
                use24Hour: config.use24Hour,
                showAMPM: config.showAMPM,
                showSeconds: config.showSeconds,
                locale: locale,
                timeZone: timeZone
            )
        )

        return parts.joined(separator: " ")
    }

    private static let formatterLock = NSLock()
    nonisolated(unsafe) private static var formatterCache: [String: DateFormatter] = [:]

    private static func formatWithDateFormatter(
        pattern: String,
        date: Date,
        locale: Locale,
        timeZone: TimeZone
    ) -> String {
        let key = "\(pattern)|\(locale.identifier)|\(timeZone.identifier)"
        formatterLock.lock()
        let formatter: DateFormatter
        if let cached = formatterCache[key] {
            formatter = cached
        } else {
            if formatterCache.count > 24 {
                formatterCache.removeAll(keepingCapacity: true)
            }
            let f = DateFormatter()
            f.locale = locale
            f.timeZone = timeZone
            f.dateFormat = pattern
            formatterCache[key] = f
            formatter = f
        }
        let output = formatter.string(from: date)
        formatterLock.unlock()
        return output
    }

    private static func truncate(_ text: String, maxLength: Int) -> String {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean.count > maxLength, maxLength > 2 else { return clean }
        return String(clean.prefix(maxLength - 1)) + "…"
    }
}
