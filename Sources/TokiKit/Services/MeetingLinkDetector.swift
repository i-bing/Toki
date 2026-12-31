import Foundation

public enum MeetingLinkDetector {
    private static let urlPattern: NSRegularExpression? = {
        let pattern = #"(?:https?://|wemeet://|zoommtg://|msteams://)[^\s<>\"'，。；！）\]】]+"#
        return try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }()

    private static let trailingTrimCharacters = CharacterSet(
        charactersIn: ".,;:!?)>]}\"'，。；：！？）》】、"
    )

    public static func detect(
        url: URL?,
        location: String?,
        notes: String?
    ) -> DetectedMeeting? {
        if let url, let direct = classify(url: url) {
            return direct
        }

        for candidateText in [location, notes].compactMap({ $0 }) where !candidateText.isEmpty {
            let extracted = extractURLs(from: candidateText)
            for foundURL in extracted {
                if let match = classify(url: foundURL) {
                    return match
                }
            }
        }

        return nil
    }

    public static func extractURLs(from text: String) -> [URL] {
        guard let regex = urlPattern else { return [] }
        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        let matches = regex.matches(in: text, options: [], range: nsRange)

        var urls: [URL] = []
        for match in matches {
            guard let swiftRange = Range(match.range, in: text) else { continue }
            let raw = String(text[swiftRange]).trimmingCharacters(in: trailingTrimCharacters)
            if let url = URL(string: raw) {
                urls.append(url)
            }
        }
        return urls
    }

    public static func classify(url: URL) -> DetectedMeeting? {
        let scheme = (url.scheme ?? "").lowercased()
        let host = (url.host ?? "").lowercased()
        let path = url.path.lowercased()
        let full = url.absoluteString.lowercased()

        // 1. Tencent Meeting / VooV Meeting (腾讯会议)
        if scheme == "wemeet"
            || host.contains("meeting.tencent.com")
            || host.contains("voovmeeting.com")
            || host.contains("wemeet.qq.com") {
            return DetectedMeeting(service: .tencentMeeting, url: url)
        }

        // 2. Feishu / Lark (飞书会议)
        if host.contains("vc.feishu.cn")
            || host.contains("meetings.feishu.cn")
            || host.contains("vc.larksuite.com")
            || host.contains("meetings.larksuite.com")
            || ((host.hasSuffix("feishu.cn") || host.hasSuffix("larksuite.com")) && path.hasPrefix("/j/")) {
            return DetectedMeeting(service: .feishu, url: url)
        }

        // 3. DingTalk (钉钉会议)
        if host.contains("meeting.dingtalk.com")
            || host.contains("conference.dingtalk.com")
            || (host.hasSuffix("dingtalk.com") && (full.contains("meeting") || full.contains("conference"))) {
            return DetectedMeeting(service: .dingTalk, url: url)
        }

        // 4. Microsoft Teams
        if scheme == "msteams"
            || (host.contains("teams.microsoft.com") && (path.contains("/meetup-join") || path.contains("/meet")))
            || (host.contains("teams.live.com") && path.contains("/meet")) {
            return DetectedMeeting(service: .teams, url: url)
        }

        // 5. Zoom
        if scheme == "zoommtg"
            || ((host == "zoom.us" || host.hasSuffix(".zoom.us") || host.hasSuffix("zoom.com.cn"))
                && (path.hasPrefix("/j/") || path.hasPrefix("/my/") || path.hasPrefix("/wc/"))) {
            return DetectedMeeting(service: .zoom, url: url)
        }

        // 6. Google Meet
        if host == "meet.google.com" && path.count >= 4 && path != "/landing" {
            return DetectedMeeting(service: .googleMeet, url: url)
        }

        // 7. Cisco Webex
        if host.hasSuffix("webex.com") && (path.contains("/meet") || path.contains("/join") || path.contains("/wbxmjs")) {
            return DetectedMeeting(service: .webex, url: url)
        }

        return nil
    }

    // MARK: - Physical Location & Apple Maps Deep-Link Helper

    private static let virtualLocationKeywords: Set<String> = [
        "zoom", "zoom meeting", "zoom 会议", "google meet", "google meet 会议", "meet",
        "microsoft teams", "microsoft teams meeting", "microsoft teams 会议", "teams", "teams meeting", "teams 会议",
        "webex", "webex meeting", "cisco webex", "feishu", "lark", "lark meeting", "feishu meeting",
        "飞书", "飞书会议", "腾讯会议", "tencent meeting", "wemeet", "voov", "voov meeting",
        "钉钉", "钉钉会议", "dingtalk", "online", "online meeting", "线上", "线上会议", "视频会议"
    ]

    public static func cleanPhysicalLocation(from rawLocation: String?) -> String? {
        guard var text = rawLocation?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else {
            return nil
        }

        // Strip embedded URLs so hybrid locations like "Room 4B https://zoom.us/j/123" keep "Room 4B"
        if let regex = urlPattern {
            let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
            text = regex.stringByReplacingMatches(in: text, options: [], range: nsRange, withTemplate: "")
        }

        let cleaned = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-·|()（）[]"))
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleaned.isEmpty else { return nil }
        if virtualLocationKeywords.contains(cleaned.lowercased()) {
            return nil
        }
        return cleaned
    }

    public static func appleMapsURL(for rawLocation: String?) -> URL? {
        guard let physical = cleanPhysicalLocation(from: rawLocation) else {
            return nil
        }
        var components = URLComponents(string: "https://maps.apple.com/")
        components?.queryItems = [URLQueryItem(name: "q", value: physical)]
        return components?.url
    }
}
