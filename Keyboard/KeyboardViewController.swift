import UIKit

final class KeyboardViewController: UIInputViewController {
    // Each row is listed right to left.
    private let rows = [
        ["أ", "إ", "آ", "ذ", "لا", "،", ".", "؟"],
        ["ض", "ص", "ث", "ق", "ف", "غ", "ع", "ه", "خ", "ح", "ج", "د"],
        ["ش", "س", "ي", "ب", "ل", "ا", "ت", "ن", "م", "ك", "ط"],
        ["ئ", "ء", "ؤ", "ر", "ى", "ة", "و", "ز", "ظ"]
    ]

    private let suggestion = UIButton(type: .system)
    private let globe = UIButton(type: .system)
    private var pending = ""
    private var replacement = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        suggestion.titleLabel?.font = .systemFont(ofSize: 22)
        suggestion.titleLabel?.lineBreakMode = .byTruncatingHead
        suggestion.addAction(UIAction { [weak self] _ in self?.applySuggestion() }, for: .touchUpInside)
        suggestion.heightAnchor.constraint(equalToConstant: 42).isActive = true

        let letterRows = rows.map { letters -> UIStackView in
            let row = UIStackView(arrangedSubviews: letters.reversed().map { letter in
                key(letter) { [weak self] in self?.type(letter) }
            })
            row.spacing = 4
            row.distribution = .fillEqually
            return row
        }

        globe.setImage(UIImage(systemName: "globe"), for: .normal)
        globe.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        let delete = key("⌫") { [weak self] in
            self?.textDocumentProxy.deleteBackward()
            self?.updateSuggestion()
        }
        let space = key("مسافة") { [weak self] in self?.type(" ") }
        let enter = key("إدخال") { [weak self] in self?.type("\n") }
        for (button, width) in [(globe, 44.0), (delete, 56.0), (enter, 72.0)] {
            let constraint = button.widthAnchor.constraint(equalToConstant: width)
            constraint.priority = UILayoutPriority(999)
            constraint.isActive = true
        }
        let bottom = UIStackView(arrangedSubviews: [globe, delete, space, enter])
        bottom.spacing = 6

        let keys = UIStackView(arrangedSubviews: letterRows + [bottom])
        keys.axis = .vertical
        keys.spacing = 6
        keys.distribution = .fillEqually

        let main = UIStackView(arrangedSubviews: [suggestion, keys])
        main.axis = .vertical
        main.spacing = 6
        main.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(main)

        let height = view.heightAnchor.constraint(equalToConstant: 300)
        height.priority = UILayoutPriority(999)
        NSLayoutConstraint.activate([
            height,
            main.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            main.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            main.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            main.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -4)
        ])
        updateSuggestion()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        globe.isHidden = !needsInputModeSwitchKey
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        updateSuggestion()
    }

    private func key(_ title: String, action: @escaping () -> Void) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.label, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: title.count <= 2 ? 21 : 15)
        button.backgroundColor = .secondarySystemGroupedBackground
        button.layer.cornerRadius = 6
        button.addAction(UIAction { _ in action() }, for: .touchUpInside)
        return button
    }

    private func type(_ text: String) {
        textDocumentProxy.insertText(text)
        updateSuggestion()
    }

    private func updateSuggestion() {
        let context = textDocumentProxy.documentContextBeforeInput ?? ""
        let line = context.components(separatedBy: "\n").last ?? ""
        let words = line.components(separatedBy: " ")
        let marked = TashkeelService.diacritize(line, mode: AppSettings.shared.mode).components(separatedBy: " ")
        // Only rewrite the words after the last one that already carries harakat.
        let start = words.lastIndex { $0.rangeOfCharacter(from: TashkeelService.harakat) != nil }.map { $0 + 1 } ?? 0
        pending = words[start...].joined(separator: " ")
        replacement = marked[start...].joined(separator: " ")
        let ready = !pending.isEmpty && pending != replacement
        suggestion.setTitle(ready ? replacement : "اكتب ثم اضغط هنا للتشكيل", for: .normal)
        suggestion.isEnabled = ready
    }

    private func applySuggestion() {
        for _ in pending { textDocumentProxy.deleteBackward() }
        textDocumentProxy.insertText(replacement)
        updateSuggestion()
    }
}
