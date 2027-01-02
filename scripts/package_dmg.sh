#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

APP_NAME="Toki"
APP_VERSION="${APP_VERSION:-0.1.0}"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/${APP_NAME}.app"
DMG_NAME="${APP_NAME}-v${APP_VERSION}-macos-arm64.dmg"
DMG_PATH="$DIST_DIR/${DMG_NAME}"

if [[ ! -d "$APP_BUNDLE" ]]; then
    APP_VERSION="$APP_VERSION" "$ROOT_DIR/scripts/build_app.sh"
fi

STAGE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/toki-dmg.XXXXXX")"
trap 'rm -rf "$STAGE_DIR"' EXIT

cp -R "$APP_BUNDLE" "$STAGE_DIR/${APP_NAME}.app"
ln -s /Applications "$STAGE_DIR/Applications"

rm -f "$DMG_PATH"
hdiutil create \
    -volname "${APP_NAME}" \
    -srcfolder "$STAGE_DIR" \
    -ov \
    -format UDZO \
    "$DMG_PATH"

codesign --force --sign - "$DMG_PATH" 2>/dev/null || true
echo "✓ Successfully packaged DMG: $DMG_PATH"
