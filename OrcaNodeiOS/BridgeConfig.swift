import Foundation

enum BridgeConfig {
    static let defaultBaseURL = "https://sakahr-pc.tail2774cd.ts.net:8443"

    static func url(_ path: String) -> URL? {
        var s = UserDefaults.standard.string(forKey: "bridgeURL") ?? defaultBaseURL
        while s.hasSuffix("/") { s.removeLast() }
        if s.isEmpty { return nil }
        return URL(string: s + path)
    }
}
