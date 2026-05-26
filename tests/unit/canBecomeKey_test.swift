import AppKit

// Unit test: verifies the BreakWindow subclass overrides canBecomeKey / canBecomeMain.
//
// Why this test exists: a borderless NSWindow defaults to canBecomeKey=false, which
// silently breaks the ⌘. emergency-skip shortcut. We discovered this in a dogfood
// session — the cat showed but ⌘. did nothing. The fix was the BreakWindow subclass.
// This test is a tripwire so a future "cleanup" that removes those overrides fails CI.
//
// Run: xcrun swiftc -framework AppKit Purrest/BreakWindow.swift tests/unit/canBecomeKey_test.swift -o /tmp/test-canbecomekey && /tmp/test-canbecomekey

@main
struct CanBecomeKeyTest {
    static func main() {
        let window = BreakWindow(
            contentRect: NSRect(x: 0, y: 0, width: 200, height: 200),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        guard window.canBecomeKey else {
            print("❌ FAIL canBecomeKey: borderless BreakWindow returns canBecomeKey=false. ⌘. shortcut will not work.")
            exit(1)
        }

        guard window.canBecomeMain else {
            print("❌ FAIL canBecomeMain: borderless BreakWindow returns canBecomeMain=false.")
            exit(1)
        }

        print("✅ PASS canBecomeKey unit test")
        exit(0)
    }
}
