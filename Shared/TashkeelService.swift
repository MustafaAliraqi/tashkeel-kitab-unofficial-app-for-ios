import Foundation
import CoreText

/// Diacritizes Arabic by shaping it with the Tashkeel Kitab font, then reading the
/// harakat glyphs that the font's OpenType rules added back out as Unicode.
public enum TashkeelService {
    public static let harakat = CharacterSet(charactersIn: "\u{064B}\u{064C}\u{064D}\u{064E}\u{064F}\u{0650}\u{0651}\u{0652}\u{0670}")

    /// Set before first use. Tests point this at the file in the repository.
    public static var fontURL: URL? = Bundle.main.url(forResource: "TashkeelKitab", withExtension: "ttf")

    private static let graphicsFont: CGFont? = fontURL
        .flatMap { CGDataProvider(url: $0 as CFURL) }
        .flatMap { CGFont($0) }

    public static var isEngineAvailable: Bool { graphicsFont != nil }

    /// Adds harakat without ever changing or removing what the user typed.
    public static func diacritize(_ text: String, mode: TashkeelMode = .full) -> String {
        guard let graphicsFont else { return text }
        // ss01 is the font's own "internal vowels only" feature.
        let features: [[CFString: Any]] = mode == .internalVowels
            ? [[kCTFontOpenTypeFeatureTag: "ss01", kCTFontOpenTypeFeatureValue: 1]] : []
        let descriptor = CTFontDescriptorCreateWithAttributes([kCTFontFeatureSettingsAttribute: features] as CFDictionary)
        let font = CTFontCreateWithGraphicsFont(graphicsFont, 32, nil, descriptor)

        return text.components(separatedBy: "\n")
            .map { diacritizeLine($0, font: font, glyphNames: graphicsFont) }
            .joined(separator: "\n")
    }

    public static func removeHarakat(from text: String) -> String {
        String(String.UnicodeScalarView(text.unicodeScalars.filter { !harakat.contains($0) }))
    }

    private static func diacritizeLine(_ line: String, font: CTFont, glyphNames: CGFont) -> String {
        if line.isEmpty { return line }
        let attributed = NSAttributedString(string: line, attributes: [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
            NSAttributedString.Key(kCTLigatureAttributeName as String): 0
        ])

        // UTF-16 index of a letter -> the marks the font drew for it.
        var marks: [Int: String] = [:]
        let runs = CTLineGetGlyphRuns(CTLineCreateWithAttributedString(attributed)) as! [CTRun]
        for run in runs {
            let count = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: count)
            var indices = [CFIndex](repeating: 0, count: count)
            CTRunGetGlyphs(run, CFRange(), &glyphs)
            CTRunGetStringIndices(run, CFRange(), &indices)

            // Right-to-left runs list glyphs in visual order; walk them in reading order.
            var order = Array(0..<count)
            if CTRunGetStatus(run).contains(.rightToLeft) { order.reverse() }
            for i in order {
                guard let name = glyphNames.name(for: glyphs[i]) as String? else { continue }
                marks[indices[i], default: ""] += harakatInGlyph(named: name)
            }
        }

        let scalars = Array(line.unicodeScalars)
        var output = String.UnicodeScalarView()
        var offset = 0
        for (i, scalar) in scalars.enumerated() {
            output.append(scalar)
            let userMarked = i + 1 < scalars.count && harakat.contains(scalars[i + 1])
            if !userMarked, !harakat.contains(scalar), let added = marks[offset] {
                output.append(contentsOf: added.unicodeScalars)
            }
            offset += scalar.utf16.count
        }
        return String(output)
    }

    /// "uni064E" or "uni0651064E" give marks; letters and "tashkeel.blank" give nothing.
    private static func harakatInGlyph(named name: String) -> String {
        guard name.hasPrefix("uni") else { return "" }
        let hex = Array(name.dropFirst(3).prefix { $0 != "." })
        guard hex.count % 4 == 0 else { return "" }
        var result = String.UnicodeScalarView()
        for start in stride(from: 0, to: hex.count, by: 4) {
            if let value = UInt32(String(hex[start..<start + 4]), radix: 16),
               let scalar = Unicode.Scalar(value), harakat.contains(scalar) {
                result.append(scalar)
            }
        }
        return String(result)
    }
}
