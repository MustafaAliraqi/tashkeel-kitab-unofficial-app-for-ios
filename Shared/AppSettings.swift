import Foundation
import SwiftUI

public final class AppSettings: ObservableObject {
    public static let shared = AppSettings()

    @Published public var mode: TashkeelMode {
        didSet { defaults.set(mode.rawValue, forKey: Keys.mode) }
    }

    private let defaults: UserDefaults

    private enum Keys {
        static let mode = "tashkeel.mode"
    }

    public init(defaults: UserDefaults = .init(suiteName: "group.com.mustafaaliraqi.tashkeelkitab") ?? .standard) {
        self.defaults = defaults
        let raw = defaults.string(forKey: Keys.mode) ?? TashkeelMode.full.rawValue
        mode = TashkeelMode(rawValue: raw) ?? .full
    }
}
