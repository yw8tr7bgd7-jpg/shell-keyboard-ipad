import Foundation
import UIKit

public enum AppearanceOption: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

public final class KeyboardPreferences {
    private let defaults: UserDefaults

    private enum Keys {
        static let appearance = "shellkeyboard.appearance"
        static let defaultTerminalMode = "shellkeyboard.defaultTerminalMode"
        static let hapticsEnabled = "shellkeyboard.hapticsEnabled"
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var appearance: AppearanceOption {
        get {
            guard let raw = defaults.string(forKey: Keys.appearance),
                  let value = AppearanceOption(rawValue: raw) else {
                return .system
            }
            return value
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.appearance)
        }
    }

    public var defaultTerminalMode: Bool {
        get { defaults.bool(forKey: Keys.defaultTerminalMode) }
        set { defaults.set(newValue, forKey: Keys.defaultTerminalMode) }
    }

    public var hapticsEnabled: Bool {
        get {
            if defaults.object(forKey: Keys.hapticsEnabled) == nil {
                return true
            }
            return defaults.bool(forKey: Keys.hapticsEnabled)
        }
        set {
            defaults.set(newValue, forKey: Keys.hapticsEnabled)
        }
    }
}

public struct KeyboardPalette {
    public let keyboardBackground: UIColor
    public let characterKeyFill: UIColor
    public let modifierKeyFill: UIColor
    public let pressedKeyFill: UIColor
    public let activeKeyFill: UIColor
    public let activeKeyText: UIColor
    public let primaryText: UIColor
    public let secondaryText: UIColor
    public let clusterBorder: UIColor
    public let keyShadow: UIColor
    public let toolbarIcon: UIColor
    public let statusText: UIColor
    public let accentGreen: UIColor

    public static let dark = KeyboardPalette(
        keyboardBackground: UIColor(red: 0.08, green: 0.10, blue: 0.13, alpha: 1.0),
        characterKeyFill: UIColor(red: 0.28, green: 0.32, blue: 0.39, alpha: 1.0),
        modifierKeyFill: UIColor(red: 0.17, green: 0.20, blue: 0.25, alpha: 1.0),
        pressedKeyFill: UIColor(red: 0.42, green: 0.48, blue: 0.58, alpha: 1.0),
        activeKeyFill: UIColor(red: 0.14, green: 0.44, blue: 0.33, alpha: 1.0),
        activeKeyText: UIColor(red: 0.88, green: 1.00, blue: 0.94, alpha: 1.0),
        primaryText: UIColor(red: 0.94, green: 0.96, blue: 0.99, alpha: 1.0),
        secondaryText: UIColor(red: 0.62, green: 0.68, blue: 0.77, alpha: 1.0),
        clusterBorder: UIColor(red: 0.36, green: 0.42, blue: 0.50, alpha: 0.8),
        keyShadow: UIColor(red: 0.02, green: 0.03, blue: 0.05, alpha: 0.7),
        toolbarIcon: UIColor(red: 0.68, green: 0.74, blue: 0.82, alpha: 1.0),
        statusText: UIColor(red: 0.29, green: 0.85, blue: 0.62, alpha: 1.0),
        accentGreen: UIColor(red: 0.20, green: 0.78, blue: 0.55, alpha: 1.0)
    )

    public static let light = KeyboardPalette(
        keyboardBackground: UIColor(red: 0.82, green: 0.84, blue: 0.87, alpha: 1.0),
        characterKeyFill: UIColor(red: 0.99, green: 0.99, blue: 1.00, alpha: 1.0),
        modifierKeyFill: UIColor(red: 0.71, green: 0.74, blue: 0.79, alpha: 1.0),
        pressedKeyFill: UIColor(red: 0.85, green: 0.88, blue: 0.93, alpha: 1.0),
        activeKeyFill: UIColor(red: 0.13, green: 0.57, blue: 0.41, alpha: 1.0),
        activeKeyText: UIColor.white,
        primaryText: UIColor(red: 0.10, green: 0.12, blue: 0.16, alpha: 1.0),
        secondaryText: UIColor(red: 0.39, green: 0.44, blue: 0.52, alpha: 1.0),
        clusterBorder: UIColor(red: 0.55, green: 0.59, blue: 0.66, alpha: 0.85),
        keyShadow: UIColor(red: 0.45, green: 0.48, blue: 0.54, alpha: 0.45),
        toolbarIcon: UIColor(red: 0.25, green: 0.29, blue: 0.36, alpha: 1.0),
        statusText: UIColor(red: 0.08, green: 0.47, blue: 0.33, alpha: 1.0),
        accentGreen: UIColor(red: 0.13, green: 0.57, blue: 0.41, alpha: 1.0)
    )

    public static func resolve(option: AppearanceOption, traitStyle: UIUserInterfaceStyle) -> KeyboardPalette {
        switch option {
        case .dark:
            return .dark
        case .light:
            return .light
        case .system:
            return traitStyle == .light ? .light : .dark
        }
    }
}
