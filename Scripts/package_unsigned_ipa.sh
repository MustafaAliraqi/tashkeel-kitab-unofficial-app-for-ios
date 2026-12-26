#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build/DerivedData/Build/Products/Release-iphoneos"
APP_PATH="$BUILD_DIR/TashkeelKitab.app"
OUTPUT_DIR="$ROOT_DIR/dist"
PAYLOAD_DIR="$ROOT_DIR/build/Payload"

if [[ ! -d "$APP_PATH" ]]; then
  echo "Expected app bundle was not found: $APP_PATH" >&2
  exit 1
fi

rm -rf "$PAYLOAD_DIR"
mkdir -p "$PAYLOAD_DIR" "$OUTPUT_DIR"
cp -R "$APP_PATH" "$PAYLOAD_DIR/"
rm -f "$OUTPUT_DIR/TashkeelKitab.ipa"
ditto -c -k --sequesterRsrc --keepParent "$PAYLOAD_DIR" "$OUTPUT_DIR/TashkeelKitab.ipa"

echo "Created $OUTPUT_DIR/TashkeelKitab.ipa"
