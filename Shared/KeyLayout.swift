import CoreGraphics
import Foundation

public enum KeyStyle: Equatable {
    case character
    case modifier
    case cluster
}

public enum KeyKind: Equatable {
    case letter(String)
    case character(primary: String, shifted: String)
    case function(Int)
    case escape
    case insert
    case deleteForward
    case backspace
    case home
    case end
    case pageUp
    case pageDown
    case tab
    case capsLock
    case returnKey
    case shift
    case terminalMode
    case ctrl
    case alt
    case globe
    case space
    case settings
    case dismiss
    case arrowUp
    case arrowDown
    case arrowLeft
    case arrowRight
}

public struct KeySpec: Identifiable, Equatable {
    public let id: String
    public let kind: KeyKind
    public let label: String
    public let subLabel: String?
    public let cornerLabel: String?
    public let sfSymbol: String?
    public let widthUnit: CGFloat
    public let style: KeyStyle
    public let isRepeatable: Bool

    public init(
        id: String,
        kind: KeyKind,
        label: String,
        subLabel: String? = nil,
        cornerLabel: String? = nil,
        sfSymbol: String? = nil,
        widthUnit: CGFloat = 1.0,
        style: KeyStyle = .character,
        isRepeatable: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.label = label
        self.subLabel = subLabel
        self.cornerLabel = cornerLabel
        self.sfSymbol = sfSymbol
        self.widthUnit = widthUnit
        self.style = style
        self.isRepeatable = isRepeatable
    }
}

public enum KeyLayout {
    /// Total width units per row. Every row sums to exactly 16.0u so columns align cleanly.
    public static let totalRowUnits: CGFloat = 16.0

    public static let rows: [[KeySpec]] = [
        // Row 1: Function row (1 + 12*1 + 1.5 + 1.5 = 16.0)
        [
            KeySpec(id: "esc", kind: .escape, label: "esc", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f1", kind: .function(1), label: "F1", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f2", kind: .function(2), label: "F2", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f3", kind: .function(3), label: "F3", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f4", kind: .function(4), label: "F4", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f5", kind: .function(5), label: "F5", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f6", kind: .function(6), label: "F6", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f7", kind: .function(7), label: "F7", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f8", kind: .function(8), label: "F8", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f9", kind: .function(9), label: "F9", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f10", kind: .function(10), label: "F10", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f11", kind: .function(11), label: "F11", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "f12", kind: .function(12), label: "F12", widthUnit: 1.0, style: .modifier),
            KeySpec(id: "ins", kind: .insert, label: "ins", widthUnit: 1.5, style: .modifier),
            KeySpec(id: "del", kind: .deleteForward, label: "del", widthUnit: 1.5, style: .modifier, isRepeatable: true),
        ],

        // Row 2: Number row (13*1 + 2.0 + 1.0 = 16.0)
        [
            KeySpec(id: "grave", kind: .character(primary: "`", shifted: "~"), label: "`", subLabel: "~"),
            KeySpec(id: "1", kind: .character(primary: "1", shifted: "!"), label: "1", subLabel: "!"),
            KeySpec(id: "2", kind: .character(primary: "2", shifted: "@"), label: "2", subLabel: "@"),
            KeySpec(id: "3", kind: .character(primary: "3", shifted: "#"), label: "3", subLabel: "#"),
            KeySpec(id: "4", kind: .character(primary: "4", shifted: "$"), label: "4", subLabel: "$"),
            KeySpec(id: "5", kind: .character(primary: "5", shifted: "%"), label: "5", subLabel: "%"),
            KeySpec(id: "6", kind: .character(primary: "6", shifted: "^"), label: "6", subLabel: "^"),
            KeySpec(id: "7", kind: .character(primary: "7", shifted: "&"), label: "7", subLabel: "&"),
            KeySpec(id: "8", kind: .character(primary: "8", shifted: "*"), label: "8", subLabel: "*"),
            KeySpec(id: "9", kind: .character(primary: "9", shifted: "("), label: "9", subLabel: "("),
            KeySpec(id: "0", kind: .character(primary: "0", shifted: ")"), label: "0", subLabel: ")"),
            KeySpec(id: "minus", kind: .character(primary: "-", shifted: "_"), label: "-", subLabel: "_"),
            KeySpec(id: "equal", kind: .character(primary: "=", shifted: "+"), label: "=", subLabel: "+"),
            KeySpec(id: "backspace", kind: .backspace, label: "", sfSymbol: "delete.left", widthUnit: 2.0, style: .modifier, isRepeatable: true),
            KeySpec(id: "home", kind: .home, label: "home", widthUnit: 1.0, style: .modifier),
        ],

        // Row 3: QWERTY row (1.5 + 12*1 + 1.5 + 1.0 = 16.0)
        [
            KeySpec(id: "tab", kind: .tab, label: "tab", widthUnit: 1.5, style: .modifier),
            KeySpec(id: "q", kind: .letter("q"), label: "q"),
            KeySpec(id: "w", kind: .letter("w"), label: "w"),
            KeySpec(id: "e", kind: .letter("e"), label: "e"),
            KeySpec(id: "r", kind: .letter("r"), label: "r"),
            KeySpec(id: "t", kind: .letter("t"), label: "t"),
            KeySpec(id: "y", kind: .letter("y"), label: "y"),
            KeySpec(id: "u", kind: .letter("u"), label: "u"),
            KeySpec(id: "i", kind: .letter("i"), label: "i"),
            KeySpec(id: "o", kind: .letter("o"), label: "o"),
            KeySpec(id: "p", kind: .letter("p"), label: "p"),
            KeySpec(id: "lbracket", kind: .character(primary: "[", shifted: "{"), label: "[", subLabel: "{"),
            KeySpec(id: "rbracket", kind: .character(primary: "]", shifted: "}"), label: "]", subLabel: "}"),
            KeySpec(id: "backslash", kind: .character(primary: "\\", shifted: "|"), label: "\\", subLabel: "|", widthUnit: 1.5),
            KeySpec(id: "end", kind: .end, label: "end", widthUnit: 1.0, style: .modifier),
        ],

        // Row 4: ASDF row (1.75 + 11*1 + 2.25 + 1.0 = 16.0)
        [
            KeySpec(id: "caps", kind: .capsLock, label: "caps", widthUnit: 1.75, style: .modifier),
            KeySpec(id: "a", kind: .letter("a"), label: "a"),
            KeySpec(id: "s", kind: .letter("s"), label: "s"),
            KeySpec(id: "d", kind: .letter("d"), label: "d"),
            KeySpec(id: "f", kind: .letter("f"), label: "f"),
            KeySpec(id: "g", kind: .letter("g"), label: "g"),
            KeySpec(id: "h", kind: .letter("h"), label: "h"),
            KeySpec(id: "j", kind: .letter("j"), label: "j"),
            KeySpec(id: "k", kind: .letter("k"), label: "k"),
            KeySpec(id: "l", kind: .letter("l"), label: "l"),
            KeySpec(id: "semicolon", kind: .character(primary: ";", shifted: ":"), label: ";", subLabel: ":"),
            KeySpec(id: "quote", kind: .character(primary: "'", shifted: "\""), label: "'", subLabel: "\""),
            KeySpec(id: "return", kind: .returnKey, label: "Return", cornerLabel: "Enter", widthUnit: 2.25, style: .modifier),
            KeySpec(id: "pgup", kind: .pageUp, label: "pgup", widthUnit: 1.0, style: .modifier),
        ],

        // Row 5: ZXCV row (2.25 + 10*1 + 1.75 + 1.0 + 1.0 = 16.0)
        [
            KeySpec(id: "shift", kind: .shift, label: "shift", widthUnit: 2.25, style: .modifier),
            KeySpec(id: "z", kind: .letter("z"), label: "z"),
            KeySpec(id: "x", kind: .letter("x"), label: "x"),
            KeySpec(id: "c", kind: .letter("c"), label: "c"),
            KeySpec(id: "v", kind: .letter("v"), label: "v"),
            KeySpec(id: "b", kind: .letter("b"), label: "b"),
            KeySpec(id: "n", kind: .letter("n"), label: "n"),
            KeySpec(id: "m", kind: .letter("m"), label: "m"),
            KeySpec(id: "comma", kind: .character(primary: ",", shifted: "<"), label: ",", subLabel: "<"),
            KeySpec(id: "period", kind: .character(primary: ".", shifted: ">"), label: ".", subLabel: ">"),
            KeySpec(id: "slash", kind: .character(primary: "/", shifted: "?"), label: "/", subLabel: "?"),
            KeySpec(id: "termMode", kind: .terminalMode, label: "", cornerLabel: "N", sfSymbol: "terminal", widthUnit: 1.75, style: .cluster),
            KeySpec(id: "up", kind: .arrowUp, label: "", sfSymbol: "arrow.up", widthUnit: 1.0, style: .cluster, isRepeatable: true),
            KeySpec(id: "pgdn", kind: .pageDown, label: "pgdn", widthUnit: 1.0, style: .modifier),
        ],

        // Row 6: Bottom row (1.25*3 + 6.75 + 1.25*2 + 1.0*3 = 16.0)
        [
            KeySpec(id: "ctrl", kind: .ctrl, label: "ctrl", widthUnit: 1.25, style: .modifier),
            KeySpec(id: "alt", kind: .alt, label: "alt", widthUnit: 1.25, style: .modifier),
            KeySpec(id: "globe", kind: .globe, label: "", sfSymbol: "globe", widthUnit: 1.25, style: .modifier),
            KeySpec(id: "space", kind: .space, label: "space", widthUnit: 6.75, style: .character),
            KeySpec(id: "settings", kind: .settings, label: "", sfSymbol: "gearshape.fill", widthUnit: 1.25, style: .modifier),
            KeySpec(id: "dismiss", kind: .dismiss, label: "", sfSymbol: "keyboard.chevron.compact.down", widthUnit: 1.25, style: .modifier),
            KeySpec(id: "left", kind: .arrowLeft, label: "", sfSymbol: "arrow.left", widthUnit: 1.0, style: .cluster, isRepeatable: true),
            KeySpec(id: "down", kind: .arrowDown, label: "", sfSymbol: "arrow.down", widthUnit: 1.0, style: .cluster, isRepeatable: true),
            KeySpec(id: "right", kind: .arrowRight, label: "", sfSymbol: "arrow.right", widthUnit: 1.0, style: .cluster, isRepeatable: true),
        ],
    ]
}
