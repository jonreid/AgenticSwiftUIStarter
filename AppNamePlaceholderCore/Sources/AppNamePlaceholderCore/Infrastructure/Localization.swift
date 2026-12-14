import Foundation

/// Looks up `key` in Core's string catalog and formats it with `args`.
///
///     // Localizable.xcstrings: "welcome_back" = "Welcome back, %@! You have %lld new messages."
///     localizedString("welcome_back", userName, messageCount)
func localizedString(_ key: String, _ args: CVarArg...) -> String {
    // swiftlint:disable:next nslocalizedstring_key
    String(format: NSLocalizedString(key, bundle: .module, comment: ""), arguments: args)
}
