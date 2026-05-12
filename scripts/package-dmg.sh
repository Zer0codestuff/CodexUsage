#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DERIVED_DATA_DIR="${DERIVED_DATA_DIR:-$ROOT_DIR/build/DerivedData}"
OUTPUT_DIR="${OUTPUT_DIR:-$ROOT_DIR/build/package}"
STAGING_DIR="$OUTPUT_DIR/Codex Usage"
DMG_PATH="$OUTPUT_DIR/CodexUsage.dmg"

cd "$ROOT_DIR"

xcodebuild build \
  -scheme CodexUsage \
  -configuration Release \
  -destination 'generic/platform=macOS' \
  -derivedDataPath "$DERIVED_DATA_DIR"

APP_PATH="$DERIVED_DATA_DIR/Build/Products/Release/CodexUsage.app"
if [[ ! -d "$APP_PATH" ]]; then
  echo "Missing built app at $APP_PATH" >&2
  exit 1
fi

rm -rf "$STAGING_DIR" "$DMG_PATH"
mkdir -p "$STAGING_DIR"
cp -R "$APP_PATH" "$STAGING_DIR/"

hdiutil create \
  -volname "Codex Usage" \
  -srcfolder "$STAGING_DIR" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

echo "$DMG_PATH"
