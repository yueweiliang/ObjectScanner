import Foundation

/// App-specific language preference. Never changes the device-wide language.
enum AppLanguage: String, CaseIterable, Sendable {
    case system = "system"
    case simplifiedChinese = "zh-Hans"
    case english = "en"
    case turkish = "tr"

    static let preferenceKey = "objectScanner.preferredLanguage"

    static var current: AppLanguage {
        AppLanguage(rawValue: UserDefaults.standard.string(forKey: preferenceKey) ?? "") ?? .system
    }

    /// Dynamic messages, engine labels and errors must use the same language
    /// as SwiftUI's environment. Keep interpolation as LocalizationValue.
    static func text(_ value: String.LocalizationValue) -> String {
        let language = current
        guard language != .system else {
            return String(localized: value)
        }
        let locale = Locale(identifier: language.rawValue)
        if let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
           let localizedBundle = Bundle(path: path) {
            return String(localized: value, bundle: localizedBundle, locale: locale)
        }
        return String(localized: value, locale: locale)
    }
}
