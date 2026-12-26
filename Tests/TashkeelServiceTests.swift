import XCTest
@testable import TashkeelKitabShared

final class TashkeelServiceTests: XCTestCase {
    func testKnownWordIsDiacritized() {
        XCTAssertEqual(TashkeelService.diacritize("القرآن", mode: .full), "القُرْآن")
    }

    func testInternalModeRemovesFinalCaseVowel() {
        let result = TashkeelService.diacritize("مرحبا", mode: .internalVowels)
        XCTAssertFalse(result.hasSuffix("\u{064B}"))
    }

    func testRemoveHarakat() {
        XCTAssertEqual(TashkeelService.removeHarakat(from: "مَرْحَبًا"), "مرحبا")
    }

    func testManualHarakatArePreserved() {
        let text = "بِسم"
        XCTAssertEqual(TashkeelService.diacritize(text), text)
    }

    func testPunctuationIsPreserved() {
        XCTAssertTrue(TashkeelService.diacritize("مرحبا،").hasSuffix("،"))
    }
}
