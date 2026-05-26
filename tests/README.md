# Purrest Tests

Three buckets, ordered cheapest → most intrusive.

| Test | Type | Cat pops? | Permissions | Time |
|------|------|-----------|-------------|------|
| `unit/canBecomeKey_test.swift` | Swift unit | no | none | <1s |
| `integration/test-skip-shortcut.sh` | shell + osascript | yes (~4s) | Accessibility | ~6s |
| `integration/test-natural-timeout.sh` | shell | yes (~15s) | none | ~22s |

## Run

```bash
./tests/run-all.sh
```

Or pick one:

```bash
./tests/integration/test-skip-shortcut.sh
```

## Cases covered

1. **canBecomeKey override exists** — borderless windows default `canBecomeKey=false`, which silently breaks ⌘. shortcut. Unit test is a tripwire.
2. **⌘. dismisses an active break** — sends the keystroke via osascript, asserts dismiss log has `reason=shortcut`.
3. **Natural timeout dismisses break** — waits the full duration, asserts dismiss log has `reason=timeout`.
4. **App stays alive after either dismiss path** — `kill -0 $PID` check post-dismiss.

## Not yet covered (gaps to be honest about)

- **Skip button click dismisses break** — would need `cliclick` or programmatic mouse-event injection. Hand-tested instead.
- **Random keys do NOT dismiss break during forced phase** — only matters once forced-phase enforcement is real (currently button + shortcut are the only exits).
- **Multi-monitor: ⌘. on secondary screen** — secondary monitors show a dimmer-only view without buttons; ⌘. should still work app-globally. Manual test only for now.
- **CoreMediaIO meeting auto-pause** — v0.2 feature, not implemented.

## Accessibility permission

The shortcut integration test uses `osascript ... keystroke` which needs:

> System Settings → Privacy & Security → Accessibility → enable for **the app that's running the script** (Terminal, iTerm, or Claude Code)

First run pops a dialog. Grant once.

## Why no XCTest target?

For an app of this size (~600 LOC) the XCTest scaffolding cost dominates the test value. Shell + a one-file Swift unit test gives the same regression-tripwire coverage with less ceremony. Revisit when the codebase passes ~2000 LOC or when CI is added.
