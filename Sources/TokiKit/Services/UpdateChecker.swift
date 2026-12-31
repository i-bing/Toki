import Foundation

public enum UpdateCheckStatus: Sendable, Equatable {
    case idle
    case checking
    case upToDate(version: String)
    case updateAvailable(latestVersion: String, releaseURL: URL)
    case failed(String)
}

public enum UpdateChecker {
    public static let repositoryURL = URL(string: "https://github.com/i-bing/Toki")!
    private static let latestReleaseAPIURL = URL(string: "https://api.github.com/repos/i-bing/Toki/releases/latest")!
    private static let fallbackReleasesURL = URL(string: "https://github.com/i-bing/Toki/releases/latest")!

    private struct GitHubReleasePayload: Decodable {
        let tag_name: String
        let html_url: String
    }

    public static func currentAppVersion(bundle: Bundle = .main) -> String {
        let raw = bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.0.3"
        return cleanVersionString(raw)
    }

    public static func cleanVersionString(_ raw: String) -> String {
        var trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        while trimmed.hasPrefix("v") || trimmed.hasPrefix("V") {
            trimmed.removeFirst()
        }
        return trimmed.isEmpty ? "0.0.0" : trimmed
    }

    public static func isRemoteVersionNewer(remoteTag: String, currentVersion: String) -> Bool {
        let cleanRemote = cleanVersionString(remoteTag)
        let cleanCurrent = cleanVersionString(currentVersion)

        let remoteCoreAndPre = cleanRemote.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)
        let currentCoreAndPre = cleanCurrent.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)

        let remoteParts = parseNumericComponents(String(remoteCoreAndPre[0]))
        let currentParts = parseNumericComponents(String(currentCoreAndPre[0]))

        let count = max(remoteParts.count, currentParts.count)
        for idx in 0..<count {
            let r = idx < remoteParts.count ? remoteParts[idx] : 0
            let c = idx < currentParts.count ? currentParts[idx] : 0
            if r != c {
                return r > c
            }
        }

        // Same numeric core: stable release is newer than a pre-release (e.g. 0.0.3 > 0.0.3-beta.1)
        let remoteIsPrerelease = remoteCoreAndPre.count > 1 && !remoteCoreAndPre[1].isEmpty
        let currentIsPrerelease = currentCoreAndPre.count > 1 && !currentCoreAndPre[1].isEmpty
        if currentIsPrerelease && !remoteIsPrerelease {
            return true
        }
        return false
    }

    public static func checkLatestRelease(currentVersion: String = currentAppVersion()) async -> UpdateCheckStatus {
        var request = URLRequest(url: latestReleaseAPIURL)
        request.httpMethod = "GET"
        request.timeoutInterval = 10
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("Toki/\(currentVersion)", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                return .failed("Invalid HTTP response")
            }
            guard (200..<300).contains(http.statusCode) else {
                return .failed("HTTP \(http.statusCode)")
            }

            let payload = try JSONDecoder().decode(GitHubReleasePayload.self, from: data)
            let latestClean = cleanVersionString(payload.tag_name)
            if isRemoteVersionNewer(remoteTag: payload.tag_name, currentVersion: currentVersion) {
                let targetURL: URL
                if let candidate = URL(string: payload.html_url),
                   candidate.scheme == "https",
                   candidate.host == "github.com" {
                    targetURL = candidate
                } else {
                    targetURL = fallbackReleasesURL
                }
                return .updateAvailable(latestVersion: latestClean, releaseURL: targetURL)
            } else {
                return .upToDate(version: cleanVersionString(currentVersion))
            }
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    private static func parseNumericComponents(_ core: String) -> [Int] {
        let strippedBuild = core.split(separator: "+", maxSplits: 1)[0]
        return strippedBuild
            .split(separator: ".")
            .map { segment in
                let digits = segment.prefix(while: \.isNumber)
                return Int(digits) ?? 0
            }
    }
}
