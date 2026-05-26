import AppKit
import Carbon.HIToolbox

/// Manages one fullscreen panel per NSScreen for the duration of a break.
/// Each window uses `.screenSaver` level + `[.canJoinAllSpaces, .fullScreenAuxiliary]`
/// so it overlays other apps' fullscreen mode (the whole point — Stretchly et al.
/// fail at this on macOS because Electron doesn't expose NSWindow level correctly).
/// Notification posted by the Carbon hot-key C callback. We listen in this class
/// to translate the OS-level hot key into a Swift method call on the main queue.
private let purrestSkipHotKeyNotification = Notification.Name("PurrestSkipHotKeyPressed")

final class BreakWindowController {
    private var windows: [NSWindow] = []
    private var onComplete: (() -> Void)?
    private var dismissTimer: Timer?
    private var hotKeyRef: EventHotKeyRef?
    private var hotKeyHandlerRef: EventHandlerRef?
    private var hotKeyObserver: NSObjectProtocol?

    func show(duration: TimeInterval, completion: @escaping () -> Void) {
        onComplete = completion

        // Register ⌘. as a Carbon global hot key. This routes the keystroke to our
        // process at the OS event-tap level, regardless of which app has keyboard
        // focus — which is what we need because .accessory apps with .screenSaver-
        // level windows do not actually receive OS keyboard events even when our
        // window reports isKeyWindow=true. No Accessibility permission required.
        registerSkipHotKey()

        let primaryScreen = NSScreen.main
        for screen in NSScreen.screens {
            let window = makeWindow(for: screen, isPrimary: screen == primaryScreen, duration: duration)
            window.makeKeyAndOrderFront(nil)
            print("[debug] window shown isPrimary=\(screen == primaryScreen) canBecomeKey=\(window.canBecomeKey) isKey=\(window.isKeyWindow) isMain=\(window.isMainWindow)")
            windows.append(window)
        }

        NSApp.activate(ignoringOtherApps: true)

        // Defer status check until after the run loop processes activation
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            for (i, w) in self.windows.enumerated() {
                print("[debug] after activate window[\(i)] isKey=\(w.isKeyWindow) isMain=\(w.isMainWindow) firstResponder=\(String(describing: w.firstResponder))")
            }
            print("[debug] NSApp.keyWindow=\(String(describing: NSApp.keyWindow)) isActive=\(NSApp.isActive)")
        }

        dismissTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            self?.dismiss(reason: "timeout")
        }
    }

    private func makeWindow(for screen: NSScreen, isPrimary: Bool, duration: TimeInterval) -> NSWindow {
        let window = BreakWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false,
            screen: screen
        )

        // The critical configuration — this is what makes Purrest cover other apps' fullscreen.
        window.level = .screenSaver
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]

        window.isOpaque = false
        window.backgroundColor = .clear  // window itself is transparent; BackdropView fills it and breathes opacity per its own animation
        window.hasShadow = false
        window.isMovable = false
        window.acceptsMouseMovedEvents = false
        window.ignoresMouseEvents = false  // we want to consume clicks
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true

        let breakView = BreakView(
            frame: NSRect(origin: .zero, size: screen.frame.size),
            isPrimary: isPrimary,
            duration: duration,
            snoozeHandler: { [weak self] reason in self?.dismiss(reason: reason) }
        )
        window.contentView = breakView
        // Primary screen's view should be first responder for keyDown events.
        if isPrimary {
            window.initialFirstResponder = breakView
        }

        return window
    }

    private func dismiss(reason: String = "timeout") {
        // Telemetry hook for integration tests; greppable in stdout.
        print("[Purrest] break_dismissed reason=\(reason)")
        fflush(stdout)

        dismissTimer?.invalidate()
        dismissTimer = nil
        for window in windows {
            window.orderOut(nil)
        }
        windows.removeAll()

        unregisterSkipHotKey()

        let cb = onComplete
        onComplete = nil
        cb?()
    }

    // MARK: - Carbon ⌘. hot key

    private func registerSkipHotKey() {
        // Subscribe to the Swift-side notification posted by the C callback.
        hotKeyObserver = NotificationCenter.default.addObserver(
            forName: purrestSkipHotKeyNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.dismiss(reason: "shortcut")
        }

        // Install C event handler. The closure is @convention(c) so it cannot
        // capture self; it just posts a notification that the observer above picks up.
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        InstallEventHandler(
            GetApplicationEventTarget(),
            { (_, _, _) -> OSStatus in
                NotificationCenter.default.post(name: purrestSkipHotKeyNotification, object: nil)
                return noErr
            },
            1,
            &eventType,
            nil,
            &hotKeyHandlerRef
        )

        // Register ⌘. (period = virtual keycode 47).
        let hotKeyID = EventHotKeyID(signature: 0x50555252 /* 'PURR' */, id: 1)
        let status = RegisterEventHotKey(
            UInt32(kVK_ANSI_Period),
            UInt32(cmdKey),
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        print("[debug] RegisterEventHotKey ⌘. status=\(status) ref=\(String(describing: hotKeyRef))")
    }

    private func unregisterSkipHotKey() {
        if let ref = hotKeyRef {
            UnregisterEventHotKey(ref)
            hotKeyRef = nil
        }
        if let handler = hotKeyHandlerRef {
            RemoveEventHandler(handler)
            hotKeyHandlerRef = nil
        }
        if let observer = hotKeyObserver {
            NotificationCenter.default.removeObserver(observer)
            hotKeyObserver = nil
        }
        print("[debug] ⌘. hot key unregistered")
    }
}
