import Foundation

// MARK: - Models

/// A tappable strip button bound to a single permission-free action.
struct ButtonConfig: Codable, Equatable {
    var title: String
    var action: Action
}

/// v0.1 action types. Deliberately limited to actions that need no special
/// permission: opening a URL and launching an app by bundle id. Shell
/// commands, keyboard injection, and text insertion are out of scope for v0.1.
enum Action: Codable, Equatable {
    case openURL(URL)
    case launchApp(bundleId: String)

    private enum CodingKeys: String, CodingKey {
        case type, url, bundleId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let type = try c.decode(String.self, forKey: .type)
        switch type {
        case "openURL":
            self = .openURL(try c.decode(URL.self, forKey: .url))
        case "launchApp":
            self = .launchApp(bundleId: try c.decode(String.self, forKey: .bundleId))
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .type, in: c,
                debugDescription: "Unsupported action type '\(type)' (v0.1 supports openURL, launchApp)")
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .openURL(let url):
            try c.encode("openURL", forKey: .type)
            try c.encode(url, forKey: .url)
        case .launchApp(let bundleId):
            try c.encode("launchApp", forKey: .type)
            try c.encode(bundleId, forKey: .bundleId)
        }
    }
}

/// Profile matched against the foreground app's bundle id. A profile whose
/// `match.bundleIds` contains "*" acts as the global fallback.
struct Profile: Codable, Equatable {
    var id: String
    var name: String
    var match: Match
    var buttons: [ButtonConfig]

    struct Match: Codable, Equatable {
        var bundleIds: [String]
    }
}

struct Config: Codable, Equatable {
    var profiles: [Profile]
}

// MARK: - Default seed

extension Config {
    static let `default` = Config(profiles: [
        Profile(
            id: "global",
            name: "Global",
            match: .init(bundleIds: ["*"]),
            buttons: [
                ButtonConfig(title: "Finder", action: .launchApp(bundleId: "com.apple.finder")),
                ButtonConfig(title: "Safari", action: .launchApp(bundleId: "com.apple.Safari")),
                ButtonConfig(title: "Terminal", action: .launchApp(bundleId: "com.apple.Terminal")),
                ButtonConfig(title: "Docs", action: .openURL(URL(string: "https://developer.apple.com/documentation/appkit")!)),
            ]),
        Profile(
            id: "safari",
            name: "Safari",
            match: .init(bundleIds: ["com.apple.Safari"]),
            buttons: [
                ButtonConfig(title: "Apple", action: .openURL(URL(string: "https://www.apple.com")!)),
                ButtonConfig(title: "GitHub", action: .openURL(URL(string: "https://github.com")!)),
            ]),
    ])
}

// MARK: - Store

/// Loads/seeds config at Application Support/TouchBarReborn/config.json.
enum ConfigStore {
    static var fileURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("TouchBarReborn/config.json")
    }

    /// Loads config from disk, seeding the default if the file is missing.
    static func load() throws -> Config {
        let url = fileURL
        if !FileManager.default.fileExists(atPath: url.path) {
            try seedDefault(at: url)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(Config.self, from: data)
    }

    private static func seedDefault(at url: URL) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(Config.default).write(to: url)
    }
}
