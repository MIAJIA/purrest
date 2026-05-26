#!/usr/bin/env bash
# Run all Purrest tests. Builds the binary first.
#
# Usage: ./tests/run-all.sh
#
# Levels:
#   - unit/    pure logic, no GUI, fast, no permissions
#   - integration/  GUI, requires Accessibility permission for keystroke injection
#                   These DO pop the cat on your screen briefly. Don't run during meetings.

set -e

ROOT="$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )/.." &> /dev/null && pwd )"
cd "$ROOT"

echo "=== Build /tmp/Purrest ==="
xcrun swiftc -target arm64-apple-macos13.0 -framework AppKit -framework Cocoa \
    Purrest/main.swift \
    Purrest/AppDelegate.swift \
    Purrest/Scheduler.swift \
    Purrest/BreakWindow.swift \
    Purrest/BreakWindowController.swift \
    Purrest/BreakView.swift \
    Purrest/AssetRotator.swift \
    -o /tmp/Purrest
echo "build OK"
echo ""

PASS=0
FAIL=0

run_test() {
    local name="$1"
    local cmd="$2"
    echo "=== $name ==="
    if eval "$cmd"; then
        PASS=$((PASS + 1))
    else
        FAIL=$((FAIL + 1))
    fi
    echo ""
}

# --- Unit ---
echo "--- Unit ---"
xcrun swiftc -framework AppKit \
    Purrest/BreakWindow.swift \
    tests/unit/canBecomeKey_test.swift \
    -o /tmp/test-canbecomekey
run_test "unit/canBecomeKey" "/tmp/test-canbecomekey"

# --- Integration ---
echo "--- Integration ---"
echo "⚠️  Integration tests pop the cat on your screen briefly."
echo "   Accessibility permission required for keystroke injection."
echo ""
run_test "integration/test-skip-shortcut"   "tests/integration/test-skip-shortcut.sh"
run_test "integration/test-natural-timeout" "tests/integration/test-natural-timeout.sh"

echo "=== Summary ==="
echo "PASS: $PASS"
echo "FAIL: $FAIL"
[ $FAIL -eq 0 ]
