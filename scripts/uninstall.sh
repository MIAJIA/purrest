#!/usr/bin/env bash
set -euo pipefail

PLIST_DST="$HOME/Library/LaunchAgents/dev.purrest.agent.plist"

launchctl bootout "gui/$UID/dev.purrest.agent" 2>/dev/null || true
rm -f "$PLIST_DST"

echo "✅ Purrest LaunchAgent unloaded and plist removed."
echo "   The .app in /Applications is left in place. Move to Trash if you want to fully remove it."
echo "   Cat folder ~/Library/Application Support/Purrest/ is preserved (your custom cats are still there)."
