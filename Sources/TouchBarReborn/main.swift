import AppKit
import SwiftUI

@main
@MainActor
final class TouchBarRebornApp: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var stripWindow: NSWindow?

    static func main() {
        let app = NSApplication.shared
        let delegate = TouchBarRebornApp()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
        showStrip()
    }

    private func setupMenuBar() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.title = "▭"
        item.button?.toolTip = "Touch Bar Reborn"

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Toggle Strip", action: #selector(toggleStrip), keyEquivalent: "t"))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q"))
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

    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }

    private func showStrip() {
        if stripWindow == nil {
            let content = StripView()
            let hosting = NSHostingController(rootView: content)
            let window = NSPanel(
                contentRect: NSRect(x: 0, y: 0, width: 780, height: 64),
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false
            )
            window.contentViewController = hosting
            window.backgroundColor = .clear
            window.isOpaque = false
            window.hasShadow = true
            window.level = .floating
            window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
            stripWindow = window
        }

        positionStripAtBottom()
        stripWindow?.orderFrontRegardless()
    }

    private func positionStripAtBottom() {
        guard let window = stripWindow,
              let screen = NSScreen.main else { return }

        let visible = screen.visibleFrame
        let size = window.frame.size
        let x = visible.midX - size.width / 2
        let y = visible.minY + 16
        window.setFrameOrigin(NSPoint(x: x, y: y))
    }
}

struct StripView: View {
    private let actions = ["Finder", "Safari", "Terminal", "Thanks", "👍"]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(actions, id: \.self) { title in
                Button(title) {
                    print("Tapped \(title)")
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(.horizontal, 16)
        .frame(width: 780, height: 64)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
