import UIKit

final class KeyButton: UIControl {
    let spec: KeySpec

    var onTap: ((KeySpec) -> Void)?
    var onRepeat: ((KeySpec) -> Void)?
    var onLongPressAlternate: ((KeySpec) -> Void)?

    private let mainLabel = UILabel()
    private let subLabel = UILabel()
    private let cornerLabel = UILabel()
    private let iconView = UIImageView()

    private var palette: KeyboardPalette = .dark
    private var isKeyActive: Bool = false
    private var isKeyPressed: Bool = false

    private var holdTimer: Timer?
    private var repeatTimer: Timer?
    private var didTriggerHoldAction: Bool = false

    init(spec: KeySpec) {
        self.spec = spec
        super.init(frame: .zero)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        invalidateTimers()
    }

    private func setupView() {
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = 6.0
        layer.masksToBounds = false
        layer.shadowOffset = CGSize(width: 0, height: 1)
        layer.shadowOpacity = 1.0
        layer.shadowRadius = 0.6
        isExclusiveTouch = false

        isAccessibilityElement = true
        accessibilityTraits = .keyboardKey
        accessibilityLabel = spec.label.isEmpty ? spec.id : spec.label

        if spec.sfSymbol != nil {
            iconView.translatesAutoresizingMaskIntoConstraints = false
            iconView.contentMode = .scaleAspectFit
            iconView.isUserInteractionEnabled = false
            addSubview(iconView)
            NSLayoutConstraint.activate([
                iconView.centerXAnchor.constraint(equalTo: centerXAnchor),
                iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
                iconView.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, multiplier: 0.65),
                iconView.heightAnchor.constraint(lessThanOrEqualTo: heightAnchor, multiplier: 0.50),
            ])
        } else if spec.subLabel != nil {
            subLabel.translatesAutoresizingMaskIntoConstraints = false
            subLabel.textAlignment = .center
            subLabel.isUserInteractionEnabled = false

            mainLabel.translatesAutoresizingMaskIntoConstraints = false
            mainLabel.textAlignment = .center
            mainLabel.isUserInteractionEnabled = false

            addSubview(subLabel)
            addSubview(mainLabel)

            NSLayoutConstraint.activate([
                subLabel.topAnchor.constraint(equalTo: topAnchor, constant: 3),
                subLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 1),
                subLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -1),

                mainLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
                mainLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 1),
                mainLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -1),
            ])
        } else {
            mainLabel.translatesAutoresizingMaskIntoConstraints = false
            mainLabel.textAlignment = .center
            mainLabel.adjustsFontSizeToFitWidth = true
            mainLabel.minimumScaleFactor = 0.65
            mainLabel.isUserInteractionEnabled = false
            addSubview(mainLabel)

            NSLayoutConstraint.activate([
                mainLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
                mainLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 3),
                mainLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -3),
            ])
        }

        if spec.cornerLabel != nil {
            cornerLabel.translatesAutoresizingMaskIntoConstraints = false
            cornerLabel.textAlignment = .right
            cornerLabel.isUserInteractionEnabled = false
            addSubview(cornerLabel)
            NSLayoutConstraint.activate([
                cornerLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
                cornerLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),
            ])
        }
    }

    func apply(
        palette: KeyboardPalette,
        state: ModifierState,
        isSettingsOpen: Bool,
        isCompactWidth: Bool
    ) {
        self.palette = palette

        switch spec.kind {
        case .shift:
            isKeyActive = state.shift.isActive
        case .capsLock:
            isKeyActive = state.capsLock
        case .ctrl:
            isKeyActive = state.ctrl
        case .alt:
            isKeyActive = state.alt
        case .terminalMode:
            isKeyActive = (state.inputMode == .terminal)
        case .settings:
            isKeyActive = isSettingsOpen
        default:
            isKeyActive = false
        }

        let mainFontSize: CGFloat = isCompactWidth ? 12 : 15
        let modFontSize: CGFloat = isCompactWidth ? 10 : 13
        let subFontSize: CGFloat = isCompactWidth ? 9 : 10.5
        let cornerFontSize: CGFloat = isCompactWidth ? 7.5 : 9

        if let symbolName = spec.sfSymbol {
            let symbolSize: CGFloat = isCompactWidth ? 13 : 16
            let config = UIImage.SymbolConfiguration(pointSize: symbolSize, weight: .medium)
            iconView.image = UIImage(systemName: symbolName, withConfiguration: config)
            iconView.tintColor = isKeyActive ? palette.activeKeyText : palette.primaryText
        }

        switch spec.kind {
        case let .letter(lower):
            mainLabel.text = state.isUppercaseLetters ? lower.uppercased() : lower
            mainLabel.font = .monospacedSystemFont(ofSize: mainFontSize, weight: .regular)
            mainLabel.textColor = palette.primaryText

        case let .character(primary, shifted):
            let showShiftedAsMain = state.isShiftedSymbols
            subLabel.text = showShiftedAsMain ? primary : shifted
            mainLabel.text = showShiftedAsMain ? shifted : primary
            subLabel.font = .monospacedSystemFont(ofSize: subFontSize, weight: .regular)
            mainLabel.font = .monospacedSystemFont(ofSize: mainFontSize, weight: .regular)
            subLabel.textColor = palette.secondaryText
            mainLabel.textColor = palette.primaryText

        case .shift:
            mainLabel.text = state.shift == .locked ? "SHIFT" : "shift"
            mainLabel.font = .monospacedSystemFont(ofSize: modFontSize, weight: .medium)
            mainLabel.textColor = isKeyActive ? palette.activeKeyText : palette.primaryText

        case .terminalMode:
            cornerLabel.text = state.inputMode.badgeText
            cornerLabel.font = .monospacedSystemFont(ofSize: cornerFontSize, weight: .semibold)
            cornerLabel.textColor = isKeyActive ? palette.activeKeyText : palette.secondaryText

        default:
            if spec.sfSymbol == nil {
                mainLabel.text = spec.label
                let isMod = (spec.style != .character)
                mainLabel.font = .monospacedSystemFont(
                    ofSize: isMod ? modFontSize : mainFontSize,
                    weight: isMod ? .medium : .regular
                )
                mainLabel.textColor = isKeyActive ? palette.activeKeyText : palette.primaryText
            }
            if let corner = spec.cornerLabel {
                cornerLabel.text = corner
                cornerLabel.font = .monospacedSystemFont(ofSize: cornerFontSize, weight: .regular)
                cornerLabel.textColor = palette.secondaryText
            }
        }

        updateAppearanceColors()
    }

    private func updateAppearanceColors() {
        let baseFill: UIColor
        if isKeyPressed {
            baseFill = palette.pressedKeyFill
        } else if isKeyActive {
            baseFill = palette.activeKeyFill
        } else {
            switch spec.style {
            case .character:
                baseFill = palette.characterKeyFill
            case .modifier, .cluster:
                baseFill = palette.modifierKeyFill
            }
        }

        backgroundColor = baseFill
        layer.shadowColor = palette.keyShadow.cgColor

        if spec.style == .cluster {
            layer.borderWidth = 0.8
            layer.borderColor = (isKeyActive ? palette.accentGreen : palette.clusterBorder).cgColor
        } else if isKeyActive {
            layer.borderWidth = 0.8
            layer.borderColor = palette.accentGreen.cgColor
        } else {
            layer.borderWidth = 0
            layer.borderColor = nil
        }
    }

    // MARK: - Touch handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard spec.kind != .globe else { return }

        isKeyPressed = true
        didTriggerHoldAction = false
        updateAppearanceColors()

        if spec.isRepeatable {
            onTap?(spec)
            didTriggerHoldAction = true
            holdTimer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: false) { [weak self] _ in
                guard let self = self else { return }
                self.repeatTimer = Timer.scheduledTimer(withTimeInterval: 0.065, repeats: true) { [weak self] _ in
                    guard let self = self else { return }
                    self.onRepeat?(self.spec)
                }
            }
        } else if spec.subLabel != nil {
            holdTimer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: false) { [weak self] _ in
                guard let self = self else { return }
                self.didTriggerHoldAction = true
                self.onLongPressAlternate?(self.spec)
            }
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        guard spec.kind != .globe else { return }

        invalidateTimers()
        let wasInside = touches.first.map { bounds.insetBy(dx: -8, dy: -8).contains($0.location(in: self)) } ?? true
        if !didTriggerHoldAction && wasInside {
            onTap?(spec)
        }
        isKeyPressed = false
        didTriggerHoldAction = false
        updateAppearanceColors()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        invalidateTimers()
        isKeyPressed = false
        didTriggerHoldAction = false
        updateAppearanceColors()
    }

    private func invalidateTimers() {
        holdTimer?.invalidate()
        holdTimer = nil
        repeatTimer?.invalidate()
        repeatTimer = nil
    }
}
