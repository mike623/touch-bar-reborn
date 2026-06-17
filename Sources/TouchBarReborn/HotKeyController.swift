import AppKit
import Carbon.HIToolbox

/// Global hotkey (⌃⌥T) via Carbon RegisterEventHotKey. This is permission-free
/// (no Accessibility prompt) and needs no third-party dependency.
///
/// ponytail: Carbon's hotkey API is the only public, permission-free way to
/// register a system-wide hotkey. The C event handler can't capture context,
/// so the controller pointer is threaded through `userData` and we hop back
/// onto the main actor in the trampoline below.
@MainActor
final class HotKeyController {
    private var hotKeyRef: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?
    private let onToggle: () -> Void

    init(onToggle: @escaping () -> Void) {
        self.onToggle = onToggle
    }

    func register() {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed))

        let selfPtr = Unmanaged.passUnretained(self).toOpaque()
        InstallEventHandler(GetApplicationEventTarget(), hotKeyHandler, 1, &eventType, selfPtr, &handlerRef)

        let hotKeyID = EventHotKeyID(signature: OSType(0x54424252 /* "TBRB" */), id: 1)
        RegisterEventHotKey(
            UInt32(kVK_ANSI_T),
            UInt32(controlKey | optionKey),
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef)
    }

    fileprivate func fire() {
        onToggle()
    }

    func unregister() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
        if let handlerRef {
            RemoveEventHandler(handlerRef)
            self.handlerRef = nil
        }
    }
}

/// C trampoline. Runs on the main run loop during event dispatch, so it is
/// safe to assume main-actor isolation.
private func hotKeyHandler(
    _ handler: EventHandlerCallRef?,
    _ event: EventRef?,
    _ userData: UnsafeMutableRawPointer?
) -> OSStatus {
    guard let userData else { return noErr }
    let controller = Unmanaged<HotKeyController>.fromOpaque(userData).takeUnretainedValue()
    MainActor.assumeIsolated {
        controller.fire()
    }
    return noErr
}
