import AppKit

/// Manages one fullscreen panel per NSScreen for the duration of a break.
/// Each window uses `.screenSaver` level + `[.canJoinAllSpaces, .fullScreenAuxiliary]`
/// so it overlays other apps' fullscreen mode (the whole point — Stretchly et al.
/// fail at this on macOS because Electron doesn't expose NSWindow level correctly).
final class BreakWindowController {
    private var windows: [NSWindow] = []
    private var onComplete: (() -> Void)?
    private var dismissTimer: Timer?

    func show(duration: TimeInterval, completion: @escaping () -> Void) {
        onComplete = completion

        let primaryScreen = NSScreen.main
        for screen in NSScreen.screens {
            let window = makeWindow(for: screen, isPrimary: screen == primaryScreen, duration: duration)
            window.makeKeyAndOrderFront(nil)
            windows.append(window)
        }

        NSApp.activate(ignoringOtherApps: true)

        dismissTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            self?.dismiss()
        }
    }

    private func makeWindow(for screen: NSScreen, isPrimary: Bool, duration: TimeInterval) -> NSWindow {
        let window = NSWindow(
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
        window.backgroundColor = NSColor.black.withAlphaComponent(0.5)  // 半透明，让用户看到后面的工作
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
            snoozeHandler: { [weak self] in self?.dismiss() }
        )
        window.contentView = breakView

        return window
    }

    private func dismiss() {
        dismissTimer?.invalidate()
        dismissTimer = nil
        for window in windows {
            window.orderOut(nil)
        }
        windows.removeAll()
        let cb = onComplete
        onComplete = nil
        cb?()
    }
}
