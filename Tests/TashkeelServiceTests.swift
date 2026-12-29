import XCTest
@testable import TashkeelKitabShared

/// Expected strings come from HarfBuzz shaping with the pinned font, so these check that CoreText agrees.
final class TashkeelServiceTests: XCTestCase {
    private let basmala = "بسم الله الرحمن الرحيم"

    override class func setUp() {
        TashkeelService.fontURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Assets/Fonts/TashkeelKitab.ttf")
    }

    func testFontLoads() {
        XCTAssertTrue(TashkeelService.isEngineAvailable, "Run: bash Scripts/fetch_font.sh")
    }

    func testFullMode() {
        XCTAssertEqual(TashkeelService.diacritize(basmala),
            "ب\u{0650}س\u{0652}م\u{0650} الل\u{0651}\u{064E}ه\u{0650} الر\u{0651}\u{064E}ح\u{0652}م\u{064E}\u{0670}ن\u{0650} الر\u{0651}\u{064E}ح\u{0650}يم\u{0650}")
    }

    func testInternalVowelsMode() {
        XCTAssertEqual(TashkeelService.diacritize(basmala, mode: .internalVowels),
            "ب\u{0650}س\u{0652}م الل\u{0651}\u{064E}ه الر\u{0651}\u{064E}ح\u{0652}م\u{064E}\u{0670}ن الر\u{0651}\u{064E}ح\u{0650}يم")
    }

    func testModernSentenceWithHamza() {
        XCTAssertEqual(TashkeelService.diacritize("ذهب الولد إلى المدرسة"),
            "ذ\u{064E}ه\u{064E}ب\u{064E} ال\u{0652}و\u{064E}ل\u{064E}د\u{0650} إ\u{0650}ل\u{064E}ى ال\u{0652}م\u{064E}د\u{0652}ر\u{064E}س\u{064E}ة\u{0650}")
    }

    func testLettersAreNeverChanged() {
        let text = "قال: بِسم الله، ثم Swift 6\nلا إله"
        let result = TashkeelService.diacritize(text)
        XCTAssertEqual(TashkeelService.removeHarakat(from: result), TashkeelService.removeHarakat(from: text))
    }
}
