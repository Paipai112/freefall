import Foundation

/// Resolve once per launch so the menu bar, onboarding and settings always agree.
public enum InterfaceLanguage {
    public static func resolve(_ choice: String, preferred: [String]) -> String {
        if choice == "en" || choice == "zh-Hans" { return choice }
        return Bundle.preferredLocalizations(from: ["en", "zh-Hans"], forPreferences: preferred).first ?? "en"
    }

    static let resources: Bundle? = {
        let language = resolve(UserDefaults.standard.string(forKey: "interfaceLanguage") ?? "system",
                               preferred: Locale.preferredLanguages)
        guard language != "en", let url = Bundle.main.url(forResource: language, withExtension: "lproj") else {
            return nil
        }
        return Bundle(url: url)
    }()
}

/// English source strings double as fallback keys. Only format strings with explicit arguments.
public func uiText(_ key: String, _ values: Any...) -> String {
    let format = InterfaceLanguage.resources?.localizedString(forKey: key, value: key, table: nil) ?? key
    guard !values.isEmpty else { return format }
    return String(format: format, arguments: values.map { String(describing: $0) as NSString })
}
