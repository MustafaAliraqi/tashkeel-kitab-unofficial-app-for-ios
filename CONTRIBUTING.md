# Contributing

Thank you for helping build Tashkeel Kitab for iOS.

## Development setup

1. Use Xcode 16 or newer on macOS.
2. Open `TashkeelKitab.xcodeproj`.
3. Select the `TashkeelKitab` scheme and run it on an iOS 17+ simulator.
4. Enable the keyboard under **Settings > General > Keyboard > Keyboards** to test the extension on a device or simulator.

## Principles

- Keep text processing on-device.
- Never send typed text to a network service.
- Preserve user-typed Arabic diacritics.
- Prefer small, reviewable dictionaries and test cases over opaque heuristics.
- Mark experimental Quranic or linguistic output clearly.

## Making changes

- Add focused XCTest coverage for new diacritization behavior.
- Keep app and keyboard targets using the code in `Shared/`.
- Do not commit signing identities, provisioning profiles, API keys, or private text data.
- Font files require an explicit compatible license before inclusion.

## Pull requests

Describe the behavior changed, test devices or simulators used, and any known linguistic limitations. Screenshots of the app or keyboard are welcome.
