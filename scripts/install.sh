#!/usr/bin/env bash
set -euo pipefail

# Install Purrest as a LaunchAgent so it auto-starts at login and survives reboots.

SCRIPT_DIR="$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
APP_PATH="/Applications/Purrest.app"
PLIST_SRC="$ROOT_DIR/Installer/dev.purrest.agent.plist"
PLIST_DST="$HOME/Library/LaunchAgents/dev.purrest.agent.plist"

if [[ ! -d "$APP_PATH" ]]; then
    echo "Error: $APP_PATH not found." >&2
    echo "Build the app first:" >&2
    echo "  xcodegen generate && xcodebuild -project Purrest.xcodeproj -configuration Release" >&2
    echo "  cp -R build/Release/Purrest.app /Applications/" >&2
    exit 1
fi

mkdir -p "$HOME/Library/LaunchAgents"
mkdir -p "$HOME/Library/Application Support/Purrest/cats"

cp "$PLIST_SRC" "$PLIST_DST"

# bootout if previously loaded — ignore failure (first install)
launchctl bootout "gui/$UID/dev.purrest.agent" 2>/dev/null || true
launchctl bootstrap "gui/$UID" "$PLIST_DST"

cat <<EOF

✅ Purrest installed.

  LaunchAgent: $PLIST_DST
  Cat folder:  $HOME/Library/Application Support/Purrest/cats/

Default: a break every 60 min for 2 min. Look for the 🐈 in your menu bar.
Drop your own cat PNG/JPG/GIF into the cat folder above to add them to the rotation.

To uninstall: ./scripts/uninstall.sh
EOF
