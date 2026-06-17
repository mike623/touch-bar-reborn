import AppKit
import Combine
import SwiftUI

enum Dock {
    case top, bottom
}

/// Observable strip contents; SwiftUI re-renders buttons when this changes.
@MainActor
final class StripModel: ObservableObject {
    @Published var buttons: [ButtonConfig] = []
    @Published var profileName: String = ""
}

@main
@MainActor
final class TouchBarRebornApp: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var stripWindow: NSPanel?
    private let model = StripModel()
    private var config = Config(profiles: [])
    private var dock: Dock = .bottom
    private var hotKey: HotKeyController?

    static func main() {
        let app = NSApplication.shared
        let delegate = TouchBarRebornApp()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        reloadConfig()
        setupMenuBar()
        observeForegroundApp()
        hotKey = HotKeyController { [weak self] in self?.toggleStrip() }
        hotKey?.register()
        showStrip()
    }

    // MARK: - Menu bar

    private func setupMenuBar() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.title = "▭"
        item.button?.toolTip = "Touch Bar Reborn"

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Toggle Strip", action: #selector(toggleStrip), keyEquivalent: "t"))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Dock Top", action: #selector(dockTop), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "Dock Bottom", action: #selector(dockBottom), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Reload Config", action: #selector(reloadConfigMenu), keyEquivalent: "r"))
        menu.addItem(NSMenuItem(title: "Reveal Config in Finder", action: #selector(revealConfig), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q"))
        // Targets default to the app delegate via the responder chain (accessory app).
        for menuItem in menu.items { menuItem.target = self }
        item.menu = menu
        statusItem = item
    }

    @objc private func toggleStrip() {
        if stripWindow?.isVisible == true {
            stripWindow?.orderOut(nil)
        } else {
            showStrip()
        }
    }

    @objc private func dockTop() { dock = .top; positionStrip() }
    @objc private func dockBottom() { dock = .bottom; positionStrip() }
    @objc private func reloadConfigMenu() { reloadConfig() }

    @objc private func revealConfig() {
        // Ensure the file exists so Finder has something to select.
        _ = try? ConfigStore.load()
        NSWorkspace.shared.activateFileViewerSelecting([ConfigStore.fileURL])
    }

    @objc private func quit() { NSApplication.shared.terminate(nil) }

    // MARK: - Config + profiles

    private func reloadConfig() {
        do {
            config = try ConfigStore.load()
        } catch {
            NSLog("TouchBarReborn: failed to load config: \(error). Falling back to default.")
            config = .default
        }
        applyProfile(for: NSWorkspace.shared.frontmostApplication?.bundleIdentifier)
    }

    private func observeForegroundApp() {
        // Selector-based observation avoids a @Sendable closure capturing the
        // main-actor delegate. The notification is delivered on the main thread.
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(activeAppChanged(_:)),
            name: NSWorkspace.didActivateApplicationNotification,
            object: nil)
    }

    @objc private func activeAppChanged(_ note: Notification) {
        let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
        applyProfile(for: app?.bundleIdentifier)
    }

    private func applyProfile(for bundleId: String?) {
        guard let profile = ProfileResolver.resolve(bundleId: bundleId, in: config) else { return }
        model.buttons = profile.buttons
        model.profileName = profile.name
    }

    // MARK: - Strip window

    private func showStrip() {
        if stripWindow == nil {
            let content = StripView(model: model) { action in ActionExecutor.run(action) }
            let hosting = NSHostingController(rootView: content)
            let window = NSPanel(
                contentRect: NSRect(x: 0, y: 0, width: 780, height: 64),
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false)
            window.contentViewController = hosting
            window.backgroundColor = .clear
            window.isOpaque = false
            window.hasShadow = true
            window.level = .floating
            window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
            stripWindow = window
        }
        positionStrip()
        stripWindow?.orderFrontRegardless()
    }

    private func positionStrip() {
        guard let window = stripWindow, let screen = NSScreen.main else { return }
        let visible = screen.visibleFrame
        let size = window.frame.size
        let x = visible.midX - size.width / 2
        let y: CGFloat
        switch dock {
        case .bottom: y = visible.minY + 16
        case .top: y = visible.maxY - size.height - 16
        }
        window.setFrameOrigin(NSPoint(x: x, y: y))
    }
}

struct StripView: View {
    @ObservedObject var model: StripModel
    let onTap: (Action) -> Void

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(model.buttons.enumerated()), id: \.offset) { _, button in
                Button(button.title) { onTap(button.action) }
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(.horizontal, 16)
        .frame(width: 780, height: 64)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
