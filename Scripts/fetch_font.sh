#!/usr/bin/env bash
# Downloads the Tashkeel Kitab font (SIL OFL 1.1) and its license from a pinned upstream commit.
set -euo pipefail
cd "$(dirname "$0")/.."

BASE=https://raw.githubusercontent.com/ieasybooks/tashkeel-kitab/525736ce062958b3cc3d2fdcaebd91efae2cdd0b
SHA=fcaffa6131604704b3828f4beb553121625a54864387d8df40cc942cdb040c5c

mkdir -p Assets/Fonts
curl -fsSL "$BASE/dist/TashkeelKitab.ttf" -o Assets/Fonts/TashkeelKitab.ttf
curl -fsSL "$BASE/LICENSE" -o Assets/Fonts/FONT-LICENSE.txt
echo "$SHA  Assets/Fonts/TashkeelKitab.ttf" | shasum -a 256 -c -
