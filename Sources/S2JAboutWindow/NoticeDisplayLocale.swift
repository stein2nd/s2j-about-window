import Foundation

/// OSS Notice (`notice.*`) の表示ロケール。
/// `@Environment(\\.locale)` だけでは macOS のアプリ単位言語が効かないことがあるため、
/// `Locale.preferredLanguages` とバンドル `localizations` の交差で解決する (ホスト `CozyBrewL10n` と同型)。
enum NoticeDisplayLocale {
    /// `hostBundle` の lproj を優先し、不足分は `moduleBundle` (`S2JAboutWindow` 同梱の `en`/`ja`) で補う。
    static func resolve(hostBundle: Bundle, moduleBundle: Bundle) -> Locale {
        let available = Set(hostBundle.localizations).union(moduleBundle.localizations)
        if let preference = Locale.preferredLanguages.first(where: { preferred in
            let language = preferred.split(separator: "-").first.map(String.init) ?? preferred
            return available.contains(language)
        }) {
            return Locale(identifier: preference)
        }
        if let code = Bundle.main.preferredLocalizations.first(where: { available.contains($0) }) {
            return Locale(identifier: code)
        }
        let fallback = hostBundle.preferredLocalizations.first
            ?? moduleBundle.preferredLocalizations.first
            ?? "en"
        return Locale(identifier: fallback)
    }
}
