#!/usr/bin/env bash
# Build a minimal Purrest.app bundle for testing camera + keyboard-focus features.
# Output: /tmp/Purrest.app
#
# Why bundle vs raw binary:
#   - Raw /tmp/Purrest cannot show camera permission dialog (no NSCameraUsageDescription source)
#   - Raw binaries with .accessory policy + .screenSaver windows don't reliably get keyboard focus
#   - .app bundle with proper Info.plist resolves both
#
# Usage:
#   ./scripts/build-app-bundle.sh && open /tmp/Purrest.app
#   PURREST_TEST_BREAK=1 PURREST_SELFIE=1 /tmp/Purrest.app/Contents/MacOS/Purrest

set -e

ROOT="$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )/.." &> /dev/null && pwd )"
APP="/tmp/Purrest.app"

echo "=== Compile ==="
xcrun swiftc -target arm64-apple-macos13.0 \
    -framework AppKit -framework Cocoa -framework Carbon -framework AVFoundation \
    "$ROOT/Purrest/main.swift" \
    "$ROOT/Purrest/AppDelegate.swift" \
    "$ROOT/Purrest/Scheduler.swift" \
    "$ROOT/Purrest/BreakWindow.swift" \
    "$ROOT/Purrest/BreakWindowController.swift" \
    "$ROOT/Purrest/BackdropView.swift" \
    "$ROOT/Purrest/BreakView.swift" \
    "$ROOT/Purrest/SelfieView.swift" \
    "$ROOT/Purrest/AssetRotator.swift" \
    -o /tmp/Purrest

echo "=== Assemble .app bundle ==="
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
mkdir -p "$APP/Contents/Resources"

cp /tmp/Purrest "$APP/Contents/MacOS/Purrest"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>           <string>Purrest</string>
    <key>CFBundleIdentifier</key>           <string>dev.purrest.Purrest</string>
    <key>CFBundleName</key>                 <string>Purrest</string>
    <key>CFBundleDisplayName</key>          <string>Purrest</string>
    <key>CFBundleVersion</key>              <string>0.2</string>
    <key>CFBundleShortVersionString</key>   <string>0.2</string>
    <key>CFBundlePackageType</key>          <string>APPL</string>
    <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
    <key>LSUIElement</key>                  <true/>
    <key>LSMinimumSystemVersion</key>       <string>13.0</string>
    <key>NSCameraUsageDescription</key>
        <string>Purrest shows you your live camera during break time so you can see yourself stretching.</string>
    <key>NSHumanReadableCopyright</key>     <string>© 2026 Mia Jia. MIT Licensed.</string>
</dict>
</plist>
EOF

echo "=== Ad-hoc sign ==="
codesign --force --deep --sign - "$APP" 2>&1 | tail -3

echo ""
echo "✅ /tmp/Purrest.app ready"
echo ""
echo "Launch (camera selfie ON):"
echo "  PURREST_TEST_BREAK=1 PURREST_SELFIE=1 PURREST_BACKDROP_MOOD=paper /tmp/Purrest.app/Contents/MacOS/Purrest &"
echo ""
echo "Or normal:"
echo "  open /tmp/Purrest.app"
