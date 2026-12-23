import Foundation

public enum InputMode: String, Equatable {
    case normal
    case terminal

    public var badgeText: String {
        switch self {
        case .normal: return "N"
        case .terminal: return "T"
        }
    }

    public var displayName: String {
        switch self {
        case .normal: return "Normal"
        case .terminal: return "Terminal (ANSI)"
        }
    }
}

public enum ShiftState: Equatable {
    case off
    case oneShot
    case locked

    public var isActive: Bool {
        self != .off
    }
}

public struct ModifierState: Equatable {
    public var shift: ShiftState = .off
    public var capsLock: Bool = false
    public var ctrl: Bool = false
    public var alt: Bool = false
    public var inputMode: InputMode = .normal

    public var isUppercaseLetters: Bool {
        shift.isActive != capsLock
    }

    public var isShiftedSymbols: Bool {
        shift.isActive
    }

    public mutating func consumeOneShotModifiers() {
        if shift == .oneShot {
            shift = .off
        }
        ctrl = false
        alt = false
    }
}

public enum KeyAction: Equatable {
    case insertText(String, feedback: String? = nil)
    case deleteBackward
    case deleteForward
    case moveCursor(Int)
    case moveLineUp
    case moveLineDown
    case moveToLineStart
    case moveToLineEnd
    case pageUp
    case pageDown
    case toggleSettings
    case dismissKeyboard
    case nextKeyboard
    case stateChangedOnly(feedback: String? = nil)
}

public final class KeyEngine {
    public private(set) var state: ModifierState
    private var lastShiftTapTime: TimeInterval = 0

    public init(initialMode: InputMode = .normal) {
        self.state = ModifierState(inputMode: initialMode)
    }

    public func setInputMode(_ mode: InputMode) {
        state.inputMode = mode
    }

    public func handleLongPressAlternate(key: KeySpec) -> KeyAction? {
        guard case let .character(_, shifted) = key.kind else {
            return nil
        }
        let text = applyAltIfNeeded(shifted)
        state.consumeOneShotModifiers()
        return .insertText(text, feedback: nil)
    }

    public func handle(key: KeySpec, now: TimeInterval = Date().timeIntervalSinceReferenceDate) -> KeyAction {
        switch key.kind {
        case .shift:
            switch state.shift {
            case .off:
                state.shift = .oneShot
                lastShiftTapTime = now
            case .oneShot:
                if now - lastShiftTapTime < 0.35 {
                    state.shift = .locked
                } else {
                    state.shift = .off
                }
            case .locked:
                state.shift = .off
            }
            return .stateChangedOnly(feedback: nil)

        case .capsLock:
            state.capsLock.toggle()
            return .stateChangedOnly(feedback: state.capsLock ? "CAPS ON" : "CAPS OFF")

        case .ctrl:
            state.ctrl.toggle()
            return .stateChangedOnly(feedback: state.ctrl ? "CTRL" : nil)

        case .alt:
            state.alt.toggle()
            return .stateChangedOnly(feedback: state.alt ? "ALT" : nil)

        case .terminalMode:
            state.inputMode = (state.inputMode == .normal) ? .terminal : .normal
            return .stateChangedOnly(feedback: state.inputMode == .terminal ? "Terminal (ANSI)" : "Normal")

        case .settings:
            return .toggleSettings

        case .dismiss:
            return .dismissKeyboard

        case .globe:
            return .nextKeyboard

        case .backspace:
            if state.alt {
                state.consumeOneShotModifiers()
                return .insertText("\u{1B}\u{7F}", feedback: "ALT+BS")
            }
            return .deleteBackward

        case .returnKey:
            let output = state.alt ? "\u{1B}\n" : "\n"
            let label = state.alt ? "ALT+RET" : nil
            state.consumeOneShotModifiers()
            return .insertText(output, feedback: label)

        case .tab:
            let shifted = state.shift.isActive
            let output: String
            let label: String?
            if shifted && state.inputMode == .terminal {
                output = "\u{1B}[Z"
                label = "SHIFT+TAB"
            } else {
                output = applyAltIfNeeded("\t")
                label = state.alt ? "ALT+TAB" : nil
            }
            state.consumeOneShotModifiers()
            return .insertText(output, feedback: label)

        case .space:
            if state.ctrl {
                let output = applyAltIfNeeded("\u{00}")
                state.consumeOneShotModifiers()
                return .insertText(output, feedback: "CTRL+SPACE")
            }
            let output = applyAltIfNeeded(" ")
            let label = state.alt ? "ALT+SPACE" : nil
            state.consumeOneShotModifiers()
            return .insertText(output, feedback: label)

        case .escape:
            if state.inputMode == .normal && (state.ctrl || state.alt || state.shift == .oneShot) {
                state.ctrl = false
                state.alt = false
                if state.shift == .oneShot { state.shift = .off }
                return .stateChangedOnly(feedback: "Cleared")
            }
            state.consumeOneShotModifiers()
            return .insertText("\u{1B}", feedback: "ESC")

        case let .letter(lower):
            if state.ctrl {
                if let ctrlChar = controlCharacter(for: lower) {
                    let prefix = state.alt ? "\u{1B}" : ""
                    let feedback = (state.alt ? "ALT+" : "") + "CTRL+\(lower.uppercased())"
                    state.consumeOneShotModifiers()
                    return .insertText(prefix + ctrlChar, feedback: feedback)
                }
            }
            let base = state.isUppercaseLetters ? lower.uppercased() : lower
            let output = applyAltIfNeeded(base)
            let feedback = state.alt ? "ALT+\(base)" : nil
            state.consumeOneShotModifiers()
            return .insertText(output, feedback: feedback)

        case let .character(primary, shifted):
            if state.ctrl {
                if let ctrlChar = controlCharacter(for: primary) {
                    let prefix = state.alt ? "\u{1B}" : ""
                    let feedback = (state.alt ? "ALT+" : "") + "CTRL+\(primary)"
                    state.consumeOneShotModifiers()
                    return .insertText(prefix + ctrlChar, feedback: feedback)
                }
            }
            let base = state.isShiftedSymbols ? shifted : primary
            let output = applyAltIfNeeded(base)
            let feedback = state.alt ? "ALT+\(base)" : nil
            state.consumeOneShotModifiers()
            return .insertText(output, feedback: feedback)

        case let .function(number):
            guard state.inputMode == .terminal else {
                return .stateChangedOnly(feedback: "F\(number): tap [>_] for Terminal")
            }
            let seq = functionKeySequence(number)
            state.consumeOneShotModifiers()
            return .insertText(seq, feedback: "F\(number)")

        case .insert:
            guard state.inputMode == .terminal else {
                return .stateChangedOnly(feedback: "ins: tap [>_] for Terminal")
            }
            let seq = csiTildeSequence(code: 2)
            state.consumeOneShotModifiers()
            return .insertText(seq, feedback: "INS")

        case .deleteForward:
            if state.inputMode == .terminal {
                let seq = csiTildeSequence(code: 3)
                state.consumeOneShotModifiers()
                return .insertText(seq, feedback: "DEL")
            }
            return .deleteForward

        case .home:
            if state.inputMode == .terminal {
                let seq = csiLetterSequence(letter: "H")
                state.consumeOneShotModifiers()
                return .insertText(seq, feedback: "HOME")
            }
            return .moveToLineStart

        case .end:
            if state.inputMode == .terminal {
                let seq = csiLetterSequence(letter: "F")
                state.consumeOneShotModifiers()
                return .insertText(seq, feedback: "END")
            }
            return .moveToLineEnd

        case .pageUp:
            if state.inputMode == .terminal {
                let seq = csiTildeSequence(code: 5)
                state.consumeOneShotModifiers()
                return .insertText(seq, feedback: "PGUP")
            }
            return .pageUp

        case .pageDown:
            if state.inputMode == .terminal {
                let seq = csiTildeSequence(code: 6)
                state.consumeOneShotModifiers()
                return .insertText(seq, feedback: "PGDN")
            }
            return .pageDown

        case .arrowUp:
            if state.inputMode == .terminal {
                let seq = csiLetterSequence(letter: "A")
                state.consumeOneShotModifiers()
                return .insertText(seq, feedback: "UP")
            }
            return .moveLineUp

        case .arrowDown:
            if state.inputMode == .terminal {
                let seq = csiLetterSequence(letter: "B")
                state.consumeOneShotModifiers()
                return .insertText(seq, feedback: "DOWN")
            }
            return .moveLineDown

        case .arrowRight:
            if state.inputMode == .terminal {
                let seq = csiLetterSequence(letter: "C")
                state.consumeOneShotModifiers()
                return .insertText(seq, feedback: "RIGHT")
            }
            return .moveCursor(1)

        case .arrowLeft:
            if state.inputMode == .terminal {
                let seq = csiLetterSequence(letter: "D")
                state.consumeOneShotModifiers()
                return .insertText(seq, feedback: "LEFT")
            }
            return .moveCursor(-1)
        }
    }

    // MARK: - Escape sequence helpers

    private func applyAltIfNeeded(_ text: String) -> String {
        state.alt ? "\u{1B}" + text : text
    }

    private func xtermModifierParam() -> Int? {
        var mod = 1
        if state.shift.isActive { mod += 1 }
        if state.alt { mod += 2 }
        if state.ctrl { mod += 4 }
        return mod > 1 ? mod : nil
    }

    private func csiLetterSequence(letter: String) -> String {
        if let mod = xtermModifierParam() {
            return "\u{1B}[1;\(mod)\(letter)"
        }
        return "\u{1B}[\(letter)"
    }

    private func csiTildeSequence(code: Int) -> String {
        if let mod = xtermModifierParam() {
            return "\u{1B}[\(code);\(mod)~"
        }
        return "\u{1B}[\(code)~"
    }

    private func functionKeySequence(_ number: Int) -> String {
        let mod = xtermModifierParam()
        switch number {
        case 1: return mod.map { "\u{1B}[1;\($0)P" } ?? "\u{1B}OP"
        case 2: return mod.map { "\u{1B}[1;\($0)Q" } ?? "\u{1B}OQ"
        case 3: return mod.map { "\u{1B}[1;\($0)R" } ?? "\u{1B}OR"
        case 4: return mod.map { "\u{1B}[1;\($0)S" } ?? "\u{1B}OS"
        case 5: return csiTildeSequence(code: 15)
        case 6: return csiTildeSequence(code: 17)
        case 7: return csiTildeSequence(code: 18)
        case 8: return csiTildeSequence(code: 19)
        case 9: return csiTildeSequence(code: 20)
        case 10: return csiTildeSequence(code: 21)
        case 11: return csiTildeSequence(code: 23)
        case 12: return csiTildeSequence(code: 24)
        default: return ""
        }
    }

    private func controlCharacter(for key: String) -> String? {
        let lower = key.lowercased()
        if let scalar = lower.unicodeScalars.first, lower.unicodeScalars.count == 1 {
            let v = scalar.value
            // a (97) ... z (122) -> 0x01 ... 0x1A
            if v >= 97 && v <= 122 {
                if let ctrlScalar = UnicodeScalar(v - 96) {
                    return String(ctrlScalar)
                }
            }
        }
        switch lower {
        case "2": return "\u{00}"
        case "[": return "\u{1B}"
        case "\\": return "\u{1C}"
        case "]": return "\u{1D}"
        case "6": return "\u{1E}"
        case "-": return "\u{1F}"
        default: return nil
        }
    }
}

// MARK: - "What arrived" visualizer for Try It screen

public struct ArrivedToken: Identifiable, Equatable {
    public let id: Int
    public let display: String
    public let isControl: Bool
}

public enum ArrivedVisualizer {
    public static func tokenize(_ text: String) -> [ArrivedToken] {
        let scalars = Array(text.unicodeScalars)
        var tokens: [ArrivedToken] = []
        var i = 0

        while i < scalars.count {
            let scalar = scalars[i]
            let val = scalar.value

            // Detect ANSI ESC sequence: ESC [ ... finalByte, or ESC O <letter>
            if val == 0x1B && i + 1 < scalars.count {
                let next = scalars[i + 1].value
                if next == 0x5B { // '['
                    var j = i + 2
                    while j < scalars.count {
                        let b = scalars[j].value
                        if b >= 0x40 && b <= 0x7E {
                            let body = String(String.UnicodeScalarView(scalars[(i + 1)...j]))
                            tokens.append(ArrivedToken(id: tokens.count, display: "ESC\(body)", isControl: true))
                            i = j + 1
                            break
                        }
                        j += 1
                    }
                    if j < scalars.count { continue }
                } else if next == 0x4F && i + 2 < scalars.count { // 'O' (F1-F4)
                    let body = String(String.UnicodeScalarView(scalars[(i + 1)...(i + 2)]))
                    tokens.append(ArrivedToken(id: tokens.count, display: "ESC\(body)", isControl: true))
                    i += 3
                    continue
                }
            }

            switch val {
            case 0x20:
                tokens.append(ArrivedToken(id: tokens.count, display: "␣", isControl: true))
            case 0x0A:
                tokens.append(ArrivedToken(id: tokens.count, display: "↵", isControl: true))
            case 0x0D:
                tokens.append(ArrivedToken(id: tokens.count, display: "CR", isControl: true))
            case 0x09:
                tokens.append(ArrivedToken(id: tokens.count, display: "⇥", isControl: true))
            case 0x1B:
                tokens.append(ArrivedToken(id: tokens.count, display: "ESC", isControl: true))
            case 0x00:
                tokens.append(ArrivedToken(id: tokens.count, display: "^@", isControl: true))
            case 0x01...0x1A:
                let letter = UnicodeScalar(val + 64)!
                tokens.append(ArrivedToken(id: tokens.count, display: "^\(letter)", isControl: true))
            case 0x1C:
                tokens.append(ArrivedToken(id: tokens.count, display: "^\\", isControl: true))
            case 0x1D:
                tokens.append(ArrivedToken(id: tokens.count, display: "^]", isControl: true))
            case 0x1E:
                tokens.append(ArrivedToken(id: tokens.count, display: "^^", isControl: true))
            case 0x1F:
                tokens.append(ArrivedToken(id: tokens.count, display: "^_", isControl: true))
            case 0x7F:
                tokens.append(ArrivedToken(id: tokens.count, display: "DEL", isControl: true))
            default:
                tokens.append(ArrivedToken(id: tokens.count, display: String(scalar), isControl: false))
            }
            i += 1
        }

        return tokens
    }
}
