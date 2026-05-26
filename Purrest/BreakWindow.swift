import AppKit

/// Borderless windows default to canBecomeKey=false on macOS, which prevents the window from
/// receiving keyboard events at all — including our ⌘. emergency-skip shortcut.
/// Override both canBecomeKey and canBecomeMain so the break panel can take key focus
/// when shown.
///
/// Discovered: 2026-05-25 dogfood session. ⌘. silently no-op'd because the window never
/// became key. Tripwire: tests/canBecomeKey_test.swift will fail if these overrides are removed.
final class BreakWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
