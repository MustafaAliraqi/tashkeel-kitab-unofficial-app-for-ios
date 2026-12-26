import Foundation

public enum TashkeelMode: String, CaseIterable, Identifiable {
    case full
    case internalVowels

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .full: "كامل"
        case .internalVowels: "داخلي"
        }
    }

    public var description: String {
        switch self {
        case .full: "جميع الحركات"
        case .internalVowels: "حروف داخل الكلمة"
        }
    }
}
