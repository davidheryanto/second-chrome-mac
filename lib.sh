# shellcheck shell=bash disable=SC2034
# Shared names for install.sh and uninstall.sh. Expects APP to be set.
APP="${APP%/}"
NAME="$(basename "$APP" .app)"
SLUG="$(printf %s "$NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-//; s/-$//')"
LABEL="local.custom-icon.$SLUG"
DIR="$HOME/Library/Application Support/custom-icon/$SLUG"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
HELPER="$DIR/Custom Icon for $NAME.app"
HELPER_EXE="custom-icon-$SLUG"
