import UIKit

final class KeyboardViewController: UIInputViewController {
    private enum EditRecord {
        case inserted(String)
        case deleted(String)
    }

    private let preferences = KeyboardPreferences()
    private lazy var engine = KeyEngine(initialMode: preferences.defaultTerminalMode ? .terminal : .normal)
    private let hapticGenerator = UIImpactFeedbackGenerator(style: .light)

    private var heightConstraint: NSLayoutConstraint?
    private let outerStack = UIStackView()
    private let topBarContainer = UIView()
    private let utilityBar = UIStackView()
    private let settingsBar = UIStackView()

    private let undoButton = UIButton(type: .system)
    private let redoButton = UIButton(type: .system)
    private let pasteButton = UIButton(type: .system)
    private let statusLabel = UILabel()

    private let themeControl = UISegmentedControl(items: AppearanceOption.allCases.map { $0.title })
    private let defaultModeButton = UIButton(type: .system)
    private let closeSettingsButton = UIButton(type: .system)

    private var keyButtons: [KeyButton] = []
    private var isSettingsOpen: Bool = false
    private var statusClearTimer: Timer?

    private var undoStack: [EditRecord] = []
    private var redoStack: [EditRecord] = []
    private let maxUndoDepth = 64

    override func viewDidLoad() {
        super.viewDidLoad()
        setupContainer()
        setupTopBar()
        setupKeyRows()
        refreshAppearanceAndKeys()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateKeyboardHeight()
        refreshAppearanceAndKeys()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        updateKeyboardHeight()
        refreshAppearanceAndKeys()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        refreshAppearanceAndKeys()
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        refreshAppearanceAndKeys()
    }

    // MARK: - Layout setup

    private func setupContainer() {
        view.translatesAutoresizingMaskIntoConstraints = false

        let constraint = view.heightAnchor.constraint(equalToConstant: 348)
        constraint.priority = UILayoutPriority(999)
        constraint.isActive = true
        heightConstraint = constraint

        outerStack.axis = .vertical
        outerStack.distribution = .fill
        outerStack.alignment = .fill
        outerStack.spacing = 6
        outerStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(outerStack)
        NSLayoutConstraint.activate([
            outerStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 6),
            outerStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            outerStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            outerStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -8),
        ])
    }

    private func setupTopBar() {
        topBarContainer.translatesAutoresizingMaskIntoConstraints = false
        topBarContainer.heightAnchor.constraint(equalToConstant: 32).isActive = true
        outerStack.addArrangedSubview(topBarContainer)

        // Utility bar: Undo / Redo / Paste + status label
        utilityBar.axis = .horizontal
        utilityBar.alignment = .center
        utilityBar.spacing = 12
        utilityBar.translatesAutoresizingMaskIntoConstraints = false
        topBarContainer.addSubview(utilityBar)

        configureToolbarIconButton(undoButton, systemName: "arrow.uturn.backward", accessibility: "Undo", action: #selector(handleUndo))
        configureToolbarIconButton(redoButton, systemName: "arrow.uturn.forward", accessibility: "Redo", action: #selector(handleRedo))
        configureToolbarIconButton(pasteButton, systemName: "doc.on.clipboard", accessibility: "Paste", action: #selector(handlePaste))

        statusLabel.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
        statusLabel.textAlignment = .right
        statusLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        utilityBar.addArrangedSubview(undoButton)
        utilityBar.addArrangedSubview(redoButton)
        utilityBar.addArrangedSubview(pasteButton)
        utilityBar.addArrangedSubview(statusLabel)

        NSLayoutConstraint.activate([
            utilityBar.topAnchor.constraint(equalTo: topBarContainer.topAnchor),
            utilityBar.leadingAnchor.constraint(equalTo: topBarContainer.leadingAnchor, constant: 4),
            utilityBar.trailingAnchor.constraint(equalTo: topBarContainer.trailingAnchor, constant: -4),
            utilityBar.bottomAnchor.constraint(equalTo: topBarContainer.bottomAnchor),
        ])

        // Inline settings bar (shown when gear key is tapped)
        settingsBar.axis = .horizontal
        settingsBar.alignment = .center
        settingsBar.spacing = 10
        settingsBar.isHidden = true
        settingsBar.translatesAutoresizingMaskIntoConstraints = false
        topBarContainer.addSubview(settingsBar)

        themeControl.selectedSegmentIndex = AppearanceOption.allCases.firstIndex(of: preferences.appearance) ?? 0
        themeControl.addTarget(self, action: #selector(handleThemeChanged), for: .valueChanged)

        var modeConfig = UIButton.Configuration.filled()
        modeConfig.contentInsets = NSDirectionalEdgeInsets(top: 4, leading: 10, bottom: 4, trailing: 10)
        modeConfig.cornerStyle = .medium
        defaultModeButton.configuration = modeConfig
        defaultModeButton.addTarget(self, action: #selector(handleToggleDefaultMode), for: .touchUpInside)

        configureToolbarIconButton(closeSettingsButton, systemName: "xmark.circle.fill", accessibility: "Close settings", action: #selector(handleCloseSettings))

        settingsBar.addArrangedSubview(themeControl)
        settingsBar.addArrangedSubview(defaultModeButton)
        settingsBar.addArrangedSubview(closeSettingsButton)

        NSLayoutConstraint.activate([
            settingsBar.topAnchor.constraint(equalTo: topBarContainer.topAnchor),
            settingsBar.leadingAnchor.constraint(equalTo: topBarContainer.leadingAnchor, constant: 4),
            settingsBar.trailingAnchor.constraint(equalTo: topBarContainer.trailingAnchor, constant: -4),
            settingsBar.bottomAnchor.constraint(equalTo: topBarContainer.bottomAnchor),
        ])
    }

    private func configureToolbarIconButton(
        _ button: UIButton,
        systemName: String,
        accessibility: String,
        action: Selector
    ) {
        let config = UIImage.SymbolConfiguration(pointSize: 15, weight: .medium)
        button.setImage(UIImage(systemName: systemName, withConfiguration: config), for: .normal)
        button.accessibilityLabel = accessibility
        button.widthAnchor.constraint(equalToConstant: 32).isActive = true
        button.heightAnchor.constraint(equalToConstant: 28).isActive = true
        button.addTarget(self, action: action, for: .touchUpInside)
    }

    private func setupKeyRows() {
        let rowsContainer = UIStackView()
        rowsContainer.axis = .vertical
        rowsContainer.distribution = .fillEqually
        rowsContainer.alignment = .fill
        rowsContainer.spacing = 5
        rowsContainer.translatesAutoresizingMaskIntoConstraints = false
        outerStack.addArrangedSubview(rowsContainer)

        let horizontalInset: CGFloat = 2.0

        for rowSpecs in KeyLayout.rows {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fill
            rowStack.alignment = .fill
            rowStack.spacing = 0
            rowsContainer.addArrangedSubview(rowStack)

            for spec in rowSpecs {
                let slot = UIView()
                slot.translatesAutoresizingMaskIntoConstraints = false
                slot.backgroundColor = .clear

                let button = KeyButton(spec: spec)
                slot.addSubview(button)
                NSLayoutConstraint.activate([
                    button.topAnchor.constraint(equalTo: slot.topAnchor),
                    button.bottomAnchor.constraint(equalTo: slot.bottomAnchor),
                    button.leadingAnchor.constraint(equalTo: slot.leadingAnchor, constant: horizontalInset),
                    button.trailingAnchor.constraint(equalTo: slot.trailingAnchor, constant: -horizontalInset),
                ])

                rowStack.addArrangedSubview(slot)
                slot.widthAnchor.constraint(
                    equalTo: rowStack.widthAnchor,
                    multiplier: spec.widthUnit / KeyLayout.totalRowUnits
                ).isActive = true

                keyButtons.append(button)

                if spec.kind == .globe {
                    button.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
                } else {
                    button.onTap = { [weak self] tapped in
                        self?.handleKeyPress(tapped)
                    }
                    button.onRepeat = { [weak self] repeated in
                        self?.handleKeyPress(repeated, isRepeat: true)
                    }
                    button.onLongPressAlternate = { [weak self] held in
                        self?.handleLongPressAlternate(held)
                    }
                }
            }
        }
    }

    private func updateKeyboardHeight() {
        let width = view.bounds.width
        let targetHeight: CGFloat
        if width >= 950 {
            targetHeight = 366
        } else if width >= 700 {
            targetHeight = 342
        } else if width > 0 {
            targetHeight = 276
        } else {
            targetHeight = 342
        }

        if heightConstraint?.constant != targetHeight {
            heightConstraint?.constant = targetHeight
        }
    }

    // MARK: - Key actions

    private func handleKeyPress(_ spec: KeySpec, isRepeat: Bool = false) {
        if !isRepeat && preferences.hapticsEnabled {
            hapticGenerator.impactOccurred()
        }
        let action = engine.handle(key: spec)
        execute(action)
        refreshAppearanceAndKeys()
    }

    private func handleLongPressAlternate(_ spec: KeySpec) {
        if preferences.hapticsEnabled {
            hapticGenerator.impactOccurred()
        }
        if let action = engine.handleLongPressAlternate(key: spec) {
            execute(action)
            refreshAppearanceAndKeys()
        }
    }

    private func execute(_ action: KeyAction) {
        switch action {
        case let .insertText(text, feedback):
            textDocumentProxy.insertText(text)
            pushUndo(.inserted(text))
            if let feedback = feedback {
                showTemporaryStatus(feedback)
            }

        case .deleteBackward:
            if let before = textDocumentProxy.documentContextBeforeInput, let last = before.last {
                pushUndo(.deleted(String(last)))
            }
            textDocumentProxy.deleteBackward()

        case .deleteForward:
            if let after = textDocumentProxy.documentContextAfterInput, let first = after.first {
                textDocumentProxy.adjustTextPosition(byCharacterOffset: 1)
                textDocumentProxy.deleteBackward()
                pushUndo(.deleted(String(first)))
            }

        case let .moveCursor(offset):
            textDocumentProxy.adjustTextPosition(byCharacterOffset: offset)

        case .moveToLineStart:
            moveCursorToLineStart()

        case .moveToLineEnd:
            moveCursorToLineEnd()

        case .moveLineUp:
            moveCursorVertically(up: true)

        case .moveLineDown:
            moveCursorVertically(up: false)

        case .pageUp:
            for _ in 0..<5 { moveCursorVertically(up: true) }

        case .pageDown:
            for _ in 0..<5 { moveCursorVertically(up: false) }

        case .toggleSettings:
            isSettingsOpen.toggle()
            updateTopBarVisibility()

        case .dismissKeyboard:
            dismissKeyboard()

        case .nextKeyboard:
            advanceToNextInputMode()

        case let .stateChangedOnly(feedback):
            if let feedback = feedback {
                showTemporaryStatus(feedback)
            }
        }
    }

    // MARK: - Normal-mode cursor navigation

    private func moveCursorToLineStart() {
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        if let lastNewline = before.lastIndex(of: "\n") {
            let offset = before.distance(from: before.index(after: lastNewline), to: before.endIndex)
            if offset > 0 {
                textDocumentProxy.adjustTextPosition(byCharacterOffset: -offset)
            }
        } else if !before.isEmpty {
            textDocumentProxy.adjustTextPosition(byCharacterOffset: -before.count)
        }
    }

    private func moveCursorToLineEnd() {
        let after = textDocumentProxy.documentContextAfterInput ?? ""
        if let firstNewline = after.firstIndex(of: "\n") {
            let offset = after.distance(from: after.startIndex, to: firstNewline)
            if offset > 0 {
                textDocumentProxy.adjustTextPosition(byCharacterOffset: offset)
            }
        } else if !after.isEmpty {
            textDocumentProxy.adjustTextPosition(byCharacterOffset: after.count)
        }
    }

    private func moveCursorVertically(up: Bool) {
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        let after = textDocumentProxy.documentContextAfterInput ?? ""

        let currentColumn: Int
        if let lastNL = before.lastIndex(of: "\n") {
            currentColumn = before.distance(from: before.index(after: lastNL), to: before.endIndex)
        } else {
            currentColumn = before.count
        }

        if up {
            guard let lastNL = before.lastIndex(of: "\n") else {
                if !before.isEmpty {
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: -before.count)
                }
                return
            }
            let prefixBeforeCurrentLine = before[..<lastNL]
            let prevLineStart: String.Index
            if let prevNL = prefixBeforeCurrentLine.lastIndex(of: "\n") {
                prevLineStart = prefixBeforeCurrentLine.index(after: prevNL)
            } else {
                prevLineStart = prefixBeforeCurrentLine.startIndex
            }
            let prevLineLength = prefixBeforeCurrentLine.distance(from: prevLineStart, to: lastNL)
            let targetColumn = min(currentColumn, prevLineLength)
            let stepBack = currentColumn + 1 + (prevLineLength - targetColumn)
            textDocumentProxy.adjustTextPosition(byCharacterOffset: -stepBack)
        } else {
            guard let firstNL = after.firstIndex(of: "\n") else {
                if !after.isEmpty {
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: after.count)
                }
                return
            }
            let distToNextLineStart = after.distance(from: after.startIndex, to: after.index(after: firstNL))
            let rest = after[after.index(after: firstNL)...]
            let nextLineLength: Int
            if let nextNL = rest.firstIndex(of: "\n") {
                nextLineLength = rest.distance(from: rest.startIndex, to: nextNL)
            } else {
                nextLineLength = rest.count
            }
            let targetColumn = min(currentColumn, nextLineLength)
            textDocumentProxy.adjustTextPosition(byCharacterOffset: distToNextLineStart + targetColumn)
        }
    }

    // MARK: - Top bar actions (Undo / Redo / Paste / Settings)

    private func pushUndo(_ record: EditRecord) {
        undoStack.append(record)
        if undoStack.count > maxUndoDepth {
            undoStack.removeFirst()
        }
        redoStack.removeAll()
    }

    @objc private func handleUndo() {
        guard let last = undoStack.popLast() else {
            showTemporaryStatus("Nothing to undo")
            return
        }
        switch last {
        case let .inserted(text):
            for _ in 0..<text.count {
                textDocumentProxy.deleteBackward()
            }
            redoStack.append(.inserted(text))
        case let .deleted(text):
            textDocumentProxy.insertText(text)
            redoStack.append(.deleted(text))
        }
        showTemporaryStatus("Undo")
    }

    @objc private func handleRedo() {
        guard let last = redoStack.popLast() else {
            showTemporaryStatus("Nothing to redo")
            return
        }
        switch last {
        case let .inserted(text):
            textDocumentProxy.insertText(text)
            undoStack.append(.inserted(text))
        case let .deleted(text):
            for _ in 0..<text.count {
                textDocumentProxy.deleteBackward()
            }
            undoStack.append(.deleted(text))
        }
        showTemporaryStatus("Redo")
    }

    @objc private func handlePaste() {
        guard hasFullAccess else {
            showTemporaryStatus("Allow Full Access in Settings to paste")
            return
        }
        if let text = UIPasteboard.general.string, !text.isEmpty {
            textDocumentProxy.insertText(text)
            pushUndo(.inserted(text))
            showTemporaryStatus("Pasted")
        } else {
            showTemporaryStatus("Clipboard empty")
        }
    }

    @objc private func handleThemeChanged() {
        let index = themeControl.selectedSegmentIndex
        guard index >= 0 && index < AppearanceOption.allCases.count else { return }
        preferences.appearance = AppearanceOption.allCases[index]
        refreshAppearanceAndKeys()
    }

    @objc private func handleToggleDefaultMode() {
        preferences.defaultTerminalMode.toggle()
        engine.setInputMode(preferences.defaultTerminalMode ? .terminal : .normal)
        refreshAppearanceAndKeys()
    }

    @objc private func handleCloseSettings() {
        isSettingsOpen = false
        updateTopBarVisibility()
        refreshAppearanceAndKeys()
    }

    private func updateTopBarVisibility() {
        utilityBar.isHidden = isSettingsOpen
        settingsBar.isHidden = !isSettingsOpen
    }

    private func showTemporaryStatus(_ message: String) {
        statusClearTimer?.invalidate()
        statusLabel.text = message
        statusClearTimer = Timer.scheduledTimer(withTimeInterval: 1.6, repeats: false) { [weak self] _ in
            self?.updateIdleStatusText()
        }
    }

    private func updateIdleStatusText() {
        var parts: [String] = []
        if engine.state.inputMode == .terminal {
            parts.append("ANSI")
        }
        if engine.state.ctrl { parts.append("CTRL") }
        if engine.state.alt { parts.append("ALT") }
        if engine.state.capsLock { parts.append("CAPS") }
        statusLabel.text = parts.joined(separator: " · ")
    }

    // MARK: - Appearance refresh

    private func refreshAppearanceAndKeys() {
        let palette = KeyboardPalette.resolve(
            option: preferences.appearance,
            traitStyle: traitCollection.userInterfaceStyle
        )
        let isCompactWidth = (view.bounds.width > 0 && view.bounds.width < 680)

        view.backgroundColor = palette.keyboardBackground

        undoButton.tintColor = palette.toolbarIcon
        redoButton.tintColor = palette.toolbarIcon
        pasteButton.tintColor = palette.toolbarIcon
        closeSettingsButton.tintColor = palette.toolbarIcon
        statusLabel.textColor = palette.statusText

        var modeConfig = defaultModeButton.configuration ?? UIButton.Configuration.filled()
        let titleString = preferences.defaultTerminalMode ? "Start: Terminal (T)" : "Start: Normal (N)"
        let nsAttr = NSAttributedString(
            string: titleString,
            attributes: [.font: UIFont.monospacedSystemFont(ofSize: 11.5, weight: .semibold)]
        )
        modeConfig.attributedTitle = AttributedString(nsAttr)
        modeConfig.baseBackgroundColor = palette.modifierKeyFill
        modeConfig.baseForegroundColor = palette.primaryText
        defaultModeButton.configuration = modeConfig

        if statusClearTimer == nil || !(statusClearTimer?.isValid ?? false) {
            updateIdleStatusText()
        }

        for button in keyButtons {
            button.apply(
                palette: palette,
                state: engine.state,
                isSettingsOpen: isSettingsOpen,
                isCompactWidth: isCompactWidth
            )
        }
    }
}
