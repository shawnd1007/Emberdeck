import Foundation

extension ManagedSource {
    func tvStreams(type: String, video: String, profile: String) async -> [NuvioStream] {
        let rows = await streams(type: type, video: video, profile: profile)
        return rows.compactMap { row in
            let hints = row["behaviorHints"] as? Object
            let target: String
            if let release = row["release"] as? NewsRelease,
               let reference = URL(string: "ember-nzb://release/" + release.id) {
                target = UsenetStreamSpec(nzbURL: reference).url.absoluteString
            } else {
                guard let url = URL(string: row.string("url")), url.scheme == "https" else { return nil }
                target = row["localPlayerOnly"] as? Bool == true
                    ? LocalPlaybackLink.store(url, profile: profile)
                    : url.absoluteString
            }
            return NuvioStream(url: target, name: row.field("name"), description: row.field("title", "description"),
                               addonName: rawValue, filename: hints?["filename"] as? String,
                               videoSize: (hints?["videoSize"] as? NSNumber)?.int64Value,
                               httpHeaders: (hints?["proxyHeaders"] as? Object)?["request"] as? [String: String])
        }
    }
}

// Keep credential-bearing URLs out of saved streams and handoff payloads.
final class LocalPlaybackLink {
    static let domain = "ember-source.invalid"
    private static let links: NSCache<NSString, LocalPlaybackLink> = {
        let cache = NSCache<NSString, LocalPlaybackLink>()
        cache.countLimit = 2048
        return cache
    }()
    private let profile: String
    private let url: URL

    private init(_ url: URL, profile: String) {
        self.url = url
        self.profile = profile
    }

    static func store(_ url: URL, profile: String) -> String {
        let token = "https://" + domain + "/" + UUID().uuidString
        links.setObject(LocalPlaybackLink(url, profile: profile), forKey: token as NSString)
        return token
    }

    static func resolve(_ token: URL, profile: String) -> URL? {
        guard let item = links.object(forKey: token.absoluteString as NSString),
              item.profile == profile else { return nil }
        return item.url
    }

    static func clear() { links.removeAllObjects() }
}
