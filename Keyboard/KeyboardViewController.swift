import UIKit
import SwiftUI

final class KeyboardViewController: UIInputViewController {
    private let letters = [
        ["ض", "ص", "ث", "ق", "ف", "غ", "ع", "ه", "خ", "ح", "ج", "د"],
        ["ش", "س", "ي", "ب", "ل", "ا", "ت", "ن", "م", "ك", "ط"],
        ["ئ", "ء", "ؤ", "ر", "ى", "ة", "و", "ز", "ظ"]
    ]

    private var suggestionLabel: UILabel!
    private var suggestionsStack: UIStackView!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemGroupedBackground

        let suggestion = UILabel()
        suggestion.text = "اكتب كلمة للحصول على اقتراح"
        suggestion.textAlignment = .center
        suggestion.font = .preferredFont(forTextStyle: .footnote)
        suggestion.textColor = .secondaryLabel
        suggestion.heightAnchor.constraint(equalToConstant: 38).isActive = true
        suggestionLabel = suggestion

        let suggestions = UIStackView()
        suggestions.axis = .horizontal
        suggestions.distribution = .fillEqually
        suggestions.spacing = 8
        suggestions.addArrangedSubview(suggestion)
        suggestionsStack = suggestions

        let keyboard = UIStackView()
        keyboard.axis = .vertical
        keyboard.spacing = 6
        keyboard.distribution = .fillEqually

        for row in letters {
            keyboard.addArrangedSubview(makeRow(row))
        }
        keyboard.addArrangedSubview(makeBottomRow())

        let main = UIStackView(arrangedSubviews: [suggestions, keyboard])
        main.axis = .vertical
        main.spacing = 6
        main.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(main)

        NSLayoutConstraint.activate([
            main.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 6),
            main.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -6),
            main.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 6),
            main.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -6)
        ])
    }

    private func makeRow(_ letters: [String]) -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 4
        row.distribution = .fillEqually
        for letter in letters.reversed() {
            row.addArrangedSubview(makeKey(letter))
        }
        return row
    }

    private func makeBottomRow() -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6
        row.distribution = .fill

        row.addArrangedSubview(makeActionKey("123", width: 0.8) { [weak self] in
            self?.textDocumentProxy.insertText("?")
        })
        row.addArrangedSubview(makeKey(" "))
        row.addArrangedSubview(makeActionKey("رجوع", width: 0.8) { [weak self] in
            self?.textDocumentProxy.deleteBackward()
        })
        row.addArrangedSubview(makeActionKey("إدخال", width: 1.2) { [weak self] in
            self?.textDocumentProxy.insertText("\n")
        })
        return row
    }

    private func makeKey(_ title: String) -> UIButton {
        makeActionKey(title, width: 1) { [weak self] in
            self?.textDocumentProxy.insertText(title)
        }
    }

    private func makeActionKey(_ title: String, width: CGFloat, action: @escaping () -> Void) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = title.count == 1 ? .systemFont(ofSize: 20, weight: .medium) : .systemFont(ofSize: 14)
        button.backgroundColor = title == " " ? UIColor.secondarySystemGroupedBackground : UIColor.systemBackground
        button.setTitleColor(.label, for: .normal)
        button.layer.cornerRadius = 6
        button.layer.shadowColor = UIColor.black.withAlphaComponent(0.15).cgColor
        button.layer.shadowOpacity = 1
        button.layer.shadowRadius = 0.5
        button.layer.shadowOffset = CGSize(width: 0, height: 1)
        button.widthAnchor.constraint(greaterThanOrEqualToConstant: 44 * width).isActive = true

        let handler = UIAction { _ in action() }
        button.addAction(handler, for: .touchUpInside)
        return button
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        updateSuggestion()
    }

    private func updateSuggestion() {
        guard let context = textDocumentProxy.documentContextBeforeInput else {
            suggestionLabel.text = "اكتب كلمة للحصول على اقتراح"
            return
        }

        let word = context.split(whereSeparator: { $0.isWhitespace || $0.isPunctuation }).last.map(String.init) ?? ""
        guard !word.isEmpty else {
            suggestionLabel.text = "اكتب كلمة للحصول على اقتراح"
            return
        }

        let mode = AppSettings.shared.mode
        let output = TashkeelService.diacritize(word, mode: mode)
        suggestionLabel.text = output == word ? "كلمة جديدة: \(word)" : output

        suggestionsStack.arrangedSubviews.dropFirst().forEach { $0.removeFromSuperview() }
        suggestionLabel.isHidden = false
        suggestionLabel.isUserInteractionEnabled = true
        suggestionLabel.textAlignment = .center
        suggestionLabel.gestureRecognizers?.forEach { suggestionLabel.removeGestureRecognizer($0) }
        suggestionLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(applySuggestion)))
    }

    @objc private func applySuggestion() {
        guard let context = textDocumentProxy.documentContextBeforeInput else { return }
        let word = context.split(whereSeparator: { $0.isWhitespace || $0.isPunctuation }).last.map(String.init) ?? ""
        guard !word.isEmpty else { return }

        let mode = AppSettings.shared.mode
        let output = TashkeelService.diacritize(word, mode: mode)
        for _ in word { textDocumentProxy.deleteBackward() }
        textDocumentProxy.insertText(output)
    }
}
