#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_PATH="$ROOT_DIR/build/Products/TashkeelKitab.app"
OUTPUT_DIR="$ROOT_DIR/dist"
PAYLOAD_DIR="$ROOT_DIR/build/Payload"

if [[ ! -d "$APP_PATH" ]]; then
  echo "Expected app bundle was not found: $APP_PATH" >&2
  exit 1
fi

bash "$ROOT_DIR/Scripts/fetch_font.sh"
# On CI, refuse to package if CoreText does not reproduce the expected harakat.
if [[ -n "${CI:-}" ]]; then
  swift test --package-path "$ROOT_DIR"
fi

rm -rf "$PAYLOAD_DIR"
mkdir -p "$PAYLOAD_DIR" "$OUTPUT_DIR"
cp -R "$APP_PATH" "$PAYLOAD_DIR/"

# The app and the keyboard extension each need their own copy of the engine font.
APP="$PAYLOAD_DIR/TashkeelKitab.app"
for bundle in "$APP" "$APP/PlugIns/TashkeelKitabKeyboard.appex"; do
  cp "$ROOT_DIR/Assets/Fonts/TashkeelKitab.ttf" "$ROOT_DIR/Assets/Fonts/FONT-LICENSE.txt" "$bundle/"
done

rm -f "$OUTPUT_DIR/TashkeelKitab.ipa"
ditto -c -k --sequesterRsrc --keepParent "$PAYLOAD_DIR" "$OUTPUT_DIR/TashkeelKitab.ipa"

echo "Created $OUTPUT_DIR/TashkeelKitab.ipa"
