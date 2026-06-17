import Foundation

/// Resolves which profile applies to a given foreground app bundle id.
/// Exact bundle-id match wins; otherwise the "*" global fallback; else nil.
enum ProfileResolver {
    static func resolve(bundleId: String?, in config: Config) -> Profile? {
        if let bundleId,
           let match = config.profiles.first(where: { $0.match.bundleIds.contains(bundleId) }) {
            return match
        }
        return config.profiles.first(where: { $0.match.bundleIds.contains("*") })
    }
}
