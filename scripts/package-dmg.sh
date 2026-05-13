#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DERIVED_DATA_DIR="${DERIVED_DATA_DIR:-$ROOT_DIR/build/DerivedData}"
OUTPUT_DIR="${OUTPUT_DIR:-$ROOT_DIR/build/package}"
STAGING_NAME="AI Usage Tracker"
STAGING_DIR="$OUTPUT_DIR/$STAGING_NAME"

cd "$ROOT_DIR"

MARKETING_VERSION="$(awk '/^[[:space:]]*MARKETING_VERSION:/ {print $2; exit}' project.yml)"
if [[ -z "${MARKETING_VERSION:-}" ]]; then
  echo "Could not read MARKETING_VERSION from project.yml" >&2
  exit 1
fi
DMG_PATH="$OUTPUT_DIR/AIUsageTracker-${MARKETING_VERSION}.dmg"

# Remove stale staging folders from older script versions so Finder does not show duplicates.
rm -rf "$OUTPUT_DIR/AI Usage Tracker" "$STAGING_DIR" "$OUTPUT_DIR/AIUsageTracker.dmg"
mkdir -p "$OUTPUT_DIR"

echo "Packaging AI Usage Tracker ${MARKETING_VERSION} (clean Release build)..."

rm -rf "$DERIVED_DATA_DIR"

xcodebuild clean build \
  -scheme AIUsageTracker \
  -configuration Release \
  -destination 'generic/platform=macOS' \
  -derivedDataPath "$DERIVED_DATA_DIR"

APP_PATH="$DERIVED_DATA_DIR/Build/Products/Release/AIUsageTracker.app"
if [[ ! -d "$APP_PATH" ]]; then
  echo "Missing built app at $APP_PATH" >&2
  exit 1
fi

rm -rf "$STAGING_DIR"
mkdir -p "$STAGING_DIR"

APP_NAME="$(basename "$APP_PATH")"
STAGED_APP="$STAGING_DIR/$APP_NAME"
rm -rf "$STAGED_APP"
# Copy the whole .app bundle (never use a trailing slash on APP_PATH — that flattens Contents to the folder root).
ditto "$APP_PATH" "$STAGED_APP"

if [[ ! -d "$STAGED_APP/Contents" ]] || [[ ! -f "$STAGED_APP/Contents/Info.plist" ]]; then
  echo "Staging failed: expected $STAGED_APP to be a valid app bundle." >&2
  exit 1
fi

rm -f "$DMG_PATH"
hdiutil create \
  -volname "$STAGING_NAME" \
  -srcfolder "$STAGING_DIR" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

echo "$DMG_PATH"
/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist" || true
/usr/libexec/PlistBuddy -c "Print CFBundleVersion" "$APP_PATH/Contents/Info.plist" || true
