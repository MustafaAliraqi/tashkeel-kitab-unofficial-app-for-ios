import Foundation

public enum TashkeelService {
    public static let harakat = CharacterSet(charactersIn: "\u{064B}\u{064C}\u{064D}\u{064E}\u{064F}\u{0650}\u{0651}\u{0652}\u{0670}")

    private static let lexicon: [String: String] = [
        "السلام": "السَّلَام",
        "عليكم": "عَلَيْكُم",
        "مرحبا": "مَرْحَبًا",
        "شكرا": "شُكْرًا",
        "العربية": "العَرَبِيَّة",
        "اللغة": "اللُّغَة",
        "القرآن": "القُرْآن",
        "بسم": "بِسْم",
        "الله": "اللَّه",
        "الرحمن": "الرَّحْمَن",
        "الرحيم": "الرَّحِيم",
        "الحمد": "الْحَمْد",
        "العالمين": "الْعَالَمِين",
        "هذا": "هَذَا",
        "هذه": "هَذِهِ",
        "ذلك": "ذَلِكَ",
        "مع": "مَع",
        "في": "فِي",
        "من": "مِن",
        "على": "عَلَى",
        "إلى": "إِلَى",
        "أن": "أَنْ",
        "إن": "إِن",
        "كان": "كَان",
        "يكون": "يَكُون",
        "كتابة": "كِتَابَة",
        "لوحة": "لَوْحَة",
        "المفاتيح": "المَفَاتِيح",
        "تطبيق": "تَطْبِيق",
        "عمل": "عَمَل",
        "جيد": "جَيِّد",
        "جديد": "جَدِيد",
        "مفتاح": "مِفْتَاح",
        "المستخدم": "المُسْتَخْدَم",
        "اليوم": "اليَوْم",
        "غدا": "غَدًا"
    ]

    public static func diacritize(_ text: String, mode: TashkeelMode = .full) -> String {
        text.split(separator: " ", omittingEmptySubsequences: false).map { part in
            diacritizePart(String(part), mode: mode)
        }.joined(separator: " ")
    }

    public static func removeHarakat(from text: String) -> String {
        text.unicodeScalars
            .filter { !harakat.contains($0) }
            .map { String($0) }
            .joined()
    }

    public static func stripFinalVowels(from word: String) -> String {
        var result = word
        let finalMarks = ["\u{064B}", "\u{064C}", "\u{064D}", "\u{064E}", "\u{064F}", "\u{0650}"]
        for mark in finalMarks {
            if result.hasSuffix(mark) {
                result.removeLast(mark.count)
            }
        }
        return result
    }

    private static func diacritizePart(_ part: String, mode: TashkeelMode) -> String {
        if part.isEmpty { return part }

        var leading = ""
        var trailing = ""
        var core = part

        while let first = core.first, first.isPunctuation {
            leading.append(first)
            core.removeFirst()
        }
        while let last = core.last, last.isPunctuation {
            trailing.insert(last, at: trailing.startIndex)
            core.removeLast()
        }

        if core.isEmpty { return leading + trailing }
        let diacritized = diacritizeWord(core, mode: mode)
        return leading + diacritized + trailing
    }

    private static func diacritizeWord(_ original: String, mode: TashkeelMode) -> String {
        let stripped = removeHarakat(from: original)
        if original.rangeOfCharacter(from: harakat) != nil {
            return original
        }
        if let known = lexicon[stripped] {
            return mode == .internalVowels ? stripFinalVowels(from: known) : known
        }
        return heuristicDiacritization(stripped, mode: mode)
    }

    private static func heuristicDiacritization(_ word: String, mode: TashkeelMode) -> String {
        let letters = Array(word)
        guard letters.count > 1 else { return word }
        var output = ""

        for (index, letter) in letters.enumerated() {
            let value = String(letter)
            output += value
            if index == letters.count - 1 { break }

            let next = String(letters[index + 1])
            if ["ا", "ي", "و", "ى"].contains(next) { continue }
            if ["ا", "ي", "و", "ى", "ء", "أ", "إ", "ؤ", "ئ"].contains(value) { continue }
            output += index == 0 ? "\u{064E}" : "\u{0650}"
        }

        if mode == .full {
            output += "\u{064F}"
        }
        return mode == .internalVowels ? stripFinalVowels(from: output) : output
    }
}
