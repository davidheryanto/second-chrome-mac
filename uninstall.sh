#!/bin/bash
# Removes the agent, helper app and files that install.sh set up for an app.
# Usage: ./uninstall.sh [app]   (default: Google Chrome Beta)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="${1:-/Applications/Google Chrome Beta.app}"
. "$HERE/lib.sh"

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$PLIST"
rm -rf "$DIR"
rmdir "$HOME/Library/Application Support/custom-icon" 2>/dev/null || true

echo "Removed the setup for $NAME."
echo "The custom icon itself stays until the app next updates."
echo "You can also remove \"Custom Icon for $NAME\" from System Settings > Privacy & Security > App Management."
