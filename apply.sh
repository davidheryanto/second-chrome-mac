#!/bin/bash
# Puts the custom icon back on the app when an update removed it, or when icon.png has changed.
# Runs from its installed folder, next to icon.png and app-path. Always exits 0, because the
# helper app shows an error window if this script fails.
DIR="$(cd "$(dirname "$0")" && pwd)"
APP="$(cat "$DIR/app-path")"
ICON="$DIR/icon.png"
STAMP="$DIR/applied.stamp"
LOG="$DIR/log.txt"
exec >>"$LOG" 2>&1
log() { echo "$(date '+%F %T') $*"; }

[ -d "$APP" ] || exit 0

FI=""
for p in /opt/homebrew/bin/fileicon /usr/local/bin/fileicon; do
  [ -x "$p" ] && FI="$p" && break
done
if [ -z "$FI" ]; then
  log "fileicon not found. Run: brew install fileicon"
  exit 0
fi

sleep 5   # let an update that is still running finish writing

if [ "$ICON" -nt "$STAMP" ] || ! "$FI" test "$APP" >/dev/null 2>&1; then
  if "$FI" set "$APP" "$ICON"; then
    touch "$STAMP"
    log "applied icon"
  else
    log "could not set the icon. Check that the helper app is turned on in System Settings > Privacy & Security > App Management"
  fi
fi

if [ "$(wc -l <"$LOG")" -gt 400 ]; then
  tail -n 200 "$LOG" >"$LOG.tmp" && mv "$LOG.tmp" "$LOG"
fi
exit 0
