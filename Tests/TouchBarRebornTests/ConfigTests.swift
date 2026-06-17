import XCTest
@testable import TouchBarReborn

final class ConfigTests: XCTestCase {
    func testDecodeOpenURLAndLaunchApp() throws {
        let json = """
        {
          "profiles": [{
            "id": "g", "name": "G",
            "match": { "bundleIds": ["*"] },
            "buttons": [
              { "title": "Docs", "action": { "type": "openURL", "url": "https://example.com" } },
              { "title": "Finder", "action": { "type": "launchApp", "bundleId": "com.apple.finder" } }
            ]
          }]
        }
        """.data(using: .utf8)!

        let config = try JSONDecoder().decode(Config.self, from: json)
        XCTAssertEqual(config.profiles.count, 1)
        XCTAssertEqual(config.profiles[0].buttons[0].action, .openURL(URL(string: "https://example.com")!))
        XCTAssertEqual(config.profiles[0].buttons[1].action, .launchApp(bundleId: "com.apple.finder"))
    }

    func testUnsupportedActionTypeThrows() {
        let json = """
        { "type": "shellCommand", "command": "rm -rf /" }
        """.data(using: .utf8)!
        XCTAssertThrowsError(try JSONDecoder().decode(Action.self, from: json))
    }

    func testRoundTrip() throws {
        let data = try JSONEncoder().encode(Config.default)
        let decoded = try JSONDecoder().decode(Config.self, from: data)
        XCTAssertEqual(decoded, Config.default)
    }
}

final class ProfileResolverTests: XCTestCase {
    private let config = Config(profiles: [
        Profile(id: "global", name: "Global", match: .init(bundleIds: ["*"]), buttons: []),
        Profile(id: "safari", name: "Safari", match: .init(bundleIds: ["com.apple.Safari"]), buttons: []),
    ])

    func testExactMatchWins() {
        XCTAssertEqual(ProfileResolver.resolve(bundleId: "com.apple.Safari", in: config)?.id, "safari")
    }

    func testFallsBackToGlobal() {
        XCTAssertEqual(ProfileResolver.resolve(bundleId: "com.unknown.app", in: config)?.id, "global")
        XCTAssertEqual(ProfileResolver.resolve(bundleId: nil, in: config)?.id, "global")
    }

    func testNilWhenNoGlobal() {
        let noGlobal = Config(profiles: [
            Profile(id: "safari", name: "Safari", match: .init(bundleIds: ["com.apple.Safari"]), buttons: [])
        ])
        XCTAssertNil(ProfileResolver.resolve(bundleId: "com.unknown.app", in: noGlobal))
    }
}
