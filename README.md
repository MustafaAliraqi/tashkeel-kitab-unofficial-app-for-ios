# Tashkeel Kitab — Unofficial iOS App

> **Unofficial project:** This repository is not affiliated with or endorsed by iEasyBooks or the Tashkeel Kitab project.

An experimental iOS application and custom keyboard for exploring Arabic tashkeel in real-world typing.

## Project status

This repository is an early scaffold. The current goal is to turn the [Tashkeel Kitab](https://github.com/ieasybooks/tashkeel-kitab) font technology from visual shaping into useful iOS keyboard behavior.

## Product goals

- A native iOS Arabic keyboard extension
- Live tashkeel suggestions for typed text
- Full and internal-vowel-only modes
- An in-app Arabic text editor
- Quran-aware and modern-standard-Arabic behavior
- Local/offline processing; no text sent to a server
- Apple System Keyboard and custom font integration
- TestFlight and App Store distribution

## Important technical note

Tashkeel Kitab is primarily an OpenType font. iOS keyboard extensions cannot change the font used by another application. The app must therefore convert unmarked text into real Arabic Unicode characters containing tashkeel marks before inserting it.

## Repository structure

```text
.
├── README.md
├── CONTRIBUTING.md
├── App/
├── Keyboard/
├── Shared/
└── Assets/
```

## Getting started

Open `TashkeelKitab.xcodeproj` in Xcode 16 or newer. The project contains:

- `App/` — SwiftUI editor and setup experience
- `Keyboard/` — iOS custom keyboard extension
- `Shared/` — reusable diacritization and settings code
- `Assets/` — placeholder app icons and future licensed font assets
- `Tests/` — XCTest coverage for the shared language engine

The app targets iOS 16 and later. Text processing is local and no network service is used.

Run the app target first, then enable **Tashkeel Kitab** in iOS Settings. The keyboard works as an independent extension and can also be started in the app's setup guide.

## GitHub Actions build

Every pull request and manual workflow run builds the iOS app on macOS and uploads an unsigned `TashkeelKitab.ipa` artifact.

Open **Actions > Build iOS IPA** and run it manually, or open/download the artifact from a pull request workflow run. The unsigned IPA is intended for inspection and a later signing/resigning step; installation normally requires signing by Apple Developer provisioning.

## Planned roles

### Maintainer

- Defines the roadmap and releases
- Reviews pull requests
- Maintains iOS signing and distribution
- Protects privacy and product quality

### iOS developers

- Build the SwiftUI application and keyboard extension
- Implement text insertion and keyboard lifecycle behavior
- Integrate signing and TestFlight automation

### Arabic language / NLP contributors

- Build and review tashkeel logic
- Define test cases and edge cases
- Review Quranic and Modern Standard Arabic output
- Identify incorrect marks and context failures

### Font/OpenType contributors

- Analyze and integrate the original font assets
- Rebuild or test OpenType shaping behavior
- Document supported features and font versions

### QA/testers

- Test on supported iOS versions and iPhone models
- Verify text insertion across apps
- Report crashes, malformed text, and keyboard layout problems

### Designers

- Design the app, keyboard themes, onboarding, and accessibility states

### Documentation and community contributors

- Improve setup documentation and examples
- Translate documentation
- Organize issues and answer support questions

## Contributing

Please read `CONTRIBUTING.md` before submitting changes.

## License

Repository code is MIT licensed. Fonts and third-party assets must only be included when their individual licenses permit it. The original Tashkeel Kitab font is governed by the SIL Open Font License 1.1 according to the upstream repository.

## Disclaimer

This is an independent experimental project. It does not provide guaranteed grammatical or Quranic accuracy, and text should be reviewed when correctness is critical.
