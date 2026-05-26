#!/usr/bin/env bash
# Integration test: ⌘. dismisses an active break (meeting escape hatch).
#
# Requires: /tmp/Purrest already built (run scripts/build-test-binary.sh first).
# Requires: Accessibility permission granted to whatever is running this script
#   (Terminal.app or Claude Code or iTerm) so osascript can send keystrokes.
#   First run will pop a system dialog — grant + re-run.
#
# What this verifies:
#   1. ⌘. while break is showing → break dismisses early
#   2. Dismissal reason is "shortcut" (not "timeout" or "button")
#   3. App process stays alive after dismissal

set -e

BINARY="${PURREST_BINARY:-/tmp/Purrest}"
LOG="/tmp/purrest-test.log"
PURREST_PID=""

cleanup() {
    [ -n "$PURREST_PID" ] && kill "$PURREST_PID" 2>/dev/null || true
    pkill -x Purrest 2>/dev/null || true
}
trap cleanup EXIT

if [ ! -x "$BINARY" ]; then
    echo "❌ $BINARY not found or not executable. Build first."
    exit 1
fi

pkill -x Purrest 2>/dev/null || true
sleep 1
rm -f "$LOG"

# Launch in test mode: 3s trigger + 15s duration
PURREST_TEST_BREAK=1 "$BINARY" > "$LOG" 2>&1 &
PURREST_PID=$!
echo "Purrest launched (PID $PURREST_PID); waiting 4s for break window…"
sleep 4

# Verify break is actually showing — check the binary's stdout for evidence
# (No dismiss log yet means break is active.)
if grep -q "break_dismissed" "$LOG"; then
    echo "❌ FAIL: break already dismissed before test could send ⌘."
    cat "$LOG"
    exit 1
fi

# Send ⌘. (requires Accessibility permission)
echo "Sending ⌘. via osascript…"
osascript -e 'tell application "System Events" to keystroke "." using {command down}' 2>&1 || {
    echo "❌ FAIL: osascript failed. Likely missing Accessibility permission."
    echo "   System Settings → Privacy & Security → Accessibility → enable for Terminal (or your shell host)."
    exit 1
}

# Give the event loop a moment
sleep 1

# Assert: log should now have a dismiss event with reason=shortcut
if grep -q "break_dismissed reason=shortcut" "$LOG"; then
    echo "✅ PASS: ⌘. dismissed the break (reason=shortcut)"
elif grep -q "break_dismissed reason=timeout" "$LOG"; then
    echo "❌ FAIL: break dismissed but by TIMEOUT, not shortcut. ⌘. did not register."
    cat "$LOG"
    exit 1
elif grep -q "break_dismissed reason=button" "$LOG"; then
    echo "❌ FAIL: break dismissed but as button click, not shortcut. Event misrouted."
    cat "$LOG"
    exit 1
else
    echo "❌ FAIL: break did not dismiss within 1s of ⌘.. Window probably not key."
    echo "--- log ---"
    cat "$LOG"
    exit 1
fi

# Assert: process is still alive (dismissing a break should not crash the app)
if kill -0 "$PURREST_PID" 2>/dev/null; then
    echo "✅ PASS: app still running after dismiss"
else
    echo "❌ FAIL: process died after ⌘."
    cat "$LOG"
    exit 1
fi

exit 0
