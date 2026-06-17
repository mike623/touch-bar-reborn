import AppKit

/// Runs a v0.1 action. Both paths use public NSWorkspace APIs and need no
/// special permission.
@MainActor
enum ActionExecutor {
    static func run(_ action: Action) {
        switch action {
        case .openURL(let url):
            NSWorkspace.shared.open(url)
        case .launchApp(let bundleId):
            guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleId) else {
                NSLog("TouchBarReborn: no app found for bundle id \(bundleId)")
                return
            }
            NSWorkspace.shared.open(url)
        }
    }
}
