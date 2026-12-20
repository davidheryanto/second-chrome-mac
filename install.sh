#!/bin/bash
# Gives a Mac app a custom icon and keeps it there across updates.
# Usage: ./install.sh [app] [icon.png] [--rebuild-helper]
# Defaults: Google Chrome Beta and the blue icon. Safe to run again, for example to swap the icon.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"

APP="/Applications/Google Chrome Beta.app"
ICON="$HERE/icons/blue.png"
REBUILD=0
n=0
for a in "$@"; do
  case "$a" in
    --rebuild-helper) REBUILD=1 ;;
    -h|--help) sed -n '2,4s/^# //p' "$0"; exit 0 ;;
    *) n=$((n+1)); if [ $n = 1 ]; then APP="$a"; elif [ $n = 2 ]; then ICON="$a"; else echo "Too many arguments" >&2; exit 1; fi ;;
  esac
done

die() { echo "$*" >&2; exit 1; }
[ "$(uname)" = Darwin ] || die "This only works on macOS."
case "$APP" in /*) ;; *) die "Give the app as a full path, for example /Applications/Google Chrome Beta.app" ;; esac
[ -d "$APP" ] || die "App not found: $APP"
[ -f "$ICON" ] || die "Icon not found: $ICON"
[ -x /opt/homebrew/bin/fileicon ] || [ -x /usr/local/bin/fileicon ] || die "fileicon is missing. Run: brew install fileicon"

. "$HERE/lib.sh"

mkdir -p "$DIR" "$HOME/Library/LaunchAgents"
cp "$HERE/apply.sh" "$DIR/apply.sh"
chmod +x "$DIR/apply.sh"
cp "$ICON" "$DIR/icon.png"
touch "$DIR/icon.png"
printf '%s\n' "$APP" >"$DIR/app-path"

# The helper app is what gets the App Management permission. Rebuilding it changes its
# signature and macOS forgets the permission, so an existing helper is kept.
BUILT=0
if [ ! -d "$HELPER" ] || [ $REBUILD = 1 ]; then
  rm -rf "$HELPER"
  esc() { printf %s "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }
  out="$(osacompile -o "$HELPER" -e "do shell script quoted form of \"$(esc "$DIR/apply.sh")\"" 2>&1)" || die "Could not build the helper app: $out"
  /usr/libexec/PlistBuddy -c "Add :LSUIElement bool true" "$HELPER/Contents/Info.plist"
  # Without a bundle identifier, and with the stock program name, System Settings lists
  # the helper as "applet". Give it both so it shows under a name that says what it is.
  /usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string $LABEL" "$HELPER/Contents/Info.plist"
  mv "$HELPER/Contents/MacOS/applet" "$HELPER/Contents/MacOS/$HELPER_EXE"
  /usr/libexec/PlistBuddy -c "Set :CFBundleExecutable $HELPER_EXE" "$HELPER/Contents/Info.plist"
  codesign --force --deep -s - "$HELPER" 2>/dev/null
  BUILT=1
fi
# A helper kept from an earlier install may still use the old program name.
EXE="$(/usr/libexec/PlistBuddy -c "Print :CFBundleExecutable" "$HELPER/Contents/Info.plist")"

xml() { printf %s "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }
cat >"$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>$(xml "$LABEL")</string>
	<key>ProgramArguments</key>
	<array>
		<string>$(xml "$HELPER/Contents/MacOS/$EXE")</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
	<key>StartInterval</key>
	<integer>21600</integer>
	<key>WatchPaths</key>
	<array>
		<string>$(xml "$APP/Contents/Info.plist")</string>
	</array>
	<key>StandardErrorPath</key>
	<string>$(xml "$DIR/log.txt")</string>
</dict>
</plist>
PLIST
plutil -lint "$PLIST" >/dev/null

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "Installed for $NAME."
echo "  Files: $DIR"
echo "  Agent: $LABEL"
if [ $BUILT = 1 ]; then
  echo
  echo "One manual step, needed for apps in /Applications:"
  echo "  1. System Settings > Privacy & Security > App Management: turn on \"Custom Icon for $NAME\"."
  echo "     macOS has just shown a notification that it was blocked. That is expected."
  echo "  2. Then run: launchctl kickstart -k gui/$(id -u)/$LABEL"
fi
echo
echo "The Dock may show the old icon until you run: killall Dock"
