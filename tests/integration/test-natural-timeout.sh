#!/usr/bin/env bash
# Integration test: a break that nobody dismisses naturally times out.
#
# What this verifies:
#   1. After test-mode 15s duration, dismiss fires automatically
#   2. Dismissal reason is "timeout"
#   3. App process stays alive after timeout (will schedule next break)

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
    echo "❌ $BINARY not found. Build first."
    exit 1
fi

pkill -x Purrest 2>/dev/null || true
sleep 1
rm -f "$LOG"

PURREST_TEST_BREAK=1 "$BINARY" > "$LOG" 2>&1 &
PURREST_PID=$!
echo "Purrest launched (PID $PURREST_PID); waiting 20s (3s trigger + 15s duration + 2s buffer)…"
sleep 20

if grep -q "break_dismissed reason=timeout" "$LOG"; then
    echo "✅ PASS: natural timeout fired (reason=timeout)"
else
    echo "❌ FAIL: no timeout dismiss in log after 20s"
    echo "--- log ---"
    cat "$LOG"
    exit 1
fi

if kill -0 "$PURREST_PID" 2>/dev/null; then
    echo "✅ PASS: app still running after timeout"
else
    echo "❌ FAIL: process died after timeout"
    exit 1
fi

exit 0
