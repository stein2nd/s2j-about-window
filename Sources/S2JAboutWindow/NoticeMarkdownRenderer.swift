import Foundation

/// Renders {@link NoticePayload} to Markdown with runtime `notice.*` localization (ADR-008).
public struct NoticeMarkdownRenderer: Sendable {
    public let stringsBundle: Bundle

    public init(stringsBundle: Bundle) {
        self.stringsBundle = stringsBundle
    }

    public init() {
        self.init(stringsBundle: Self.defaultStringsBundle)
    }

    private static var defaultStringsBundle: Bundle {
        #if SWIFT_PACKAGE
            Bundle.module
        #else
            Bundle(for: AboutViewModel.self)
        #endif
    }

    public func render(payload: NoticePayload, locale: Locale) -> String {
        let doc = payload.document
        let title = translate("notice.title", locale: locale, doc.titleProductName)
        let generatedLine = formatGeneratedLine(doc.generatedAt, locale: locale)

        var intro = [translate("notice.intro", locale: locale)]
        if let copyrightLine = copyrightNoticeLine(company: doc.company, locale: locale) {
            intro.append("")
            intro.append(copyrightLine)
        }

        let licenseResult = NoticeLicenseBlocks.build(
            packages: doc.packages,
            extracted: payload.extractedLicenses
        )

        var parts: [String] = [
            "# \(title)",
            "",
            generatedLine,
            ""
        ]
        parts.append(contentsOf: intro)
        parts.append("")
        parts.append("## \(translate("notice.heading.components", locale: locale))")
        parts.append("")
        parts.append(componentsTable(packages: doc.packages, locale: locale))
        parts.append("")
        parts.append("## \(translate("notice.heading.licenses", locale: locale))")
        parts.append(licensesMarkdown(blocks: licenseResult.blocks, locale: locale))
        parts.append("")
        parts.append("## \(translate("notice.heading.offer", locale: locale))")
        parts.append("")
        parts.append(contentsOf: offerOfSourceParagraphs(company: doc.company, locale: locale))
        parts.append("")
        parts.append(
            translate(
                "notice.generator",
                locale: locale,
                payload.boilerplateArgs.generatorCli,
                payload.boilerplateArgs.generatorVersion
            )
        )
        parts.append("")
        return parts.joined(separator: "\n")
    }

    private func formatGeneratedLine(_ generatedAt: String, locale: Locale) -> String {
        let day = String(generatedAt.prefix(10))
        if day.range(of: #"^\d{4}-\d{2}-\d{2}$"#, options: .regularExpression) != nil {
            return translate("notice.generated", locale: locale, day)
        }
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = ISO8601DateFormatter().date(from: generatedAt)
            ?? fractional.date(from: generatedAt)
        {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(secondsFromGMT: 0)
            formatter.dateFormat = "yyyy-MM-dd"
            return translate("notice.generated", locale: locale, formatter.string(from: date))
        }
        return translate("notice.generated", locale: locale, generatedAt)
    }

    private func componentsTable(packages: [NoticePackageRecord], locale: Locale) -> String {
        let header = "| \(translate("notice.table.name", locale: locale)) "
            + "| \(translate("notice.table.version", locale: locale)) "
            + "| \(translate("notice.table.license", locale: locale)) "
            + "| \(translate("notice.table.copyright", locale: locale)) |"
        var lines = [header, "|---|---|---|---|"]
        for pkg in packages {
            let license = pkg.licenseSpdx ?? "(unknown)"
            let copyright = pkg.copyright?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            lines.append(
                "| \(escapeTableCell(pkg.name)) | \(escapeTableCell(pkg.version)) "
                    + "| \(escapeTableCell(license)) | \(escapeTableCell(copyright)) |"
            )
        }
        return lines.joined(separator: "\n")
    }

    private func licensesMarkdown(blocks: [NoticeLicenseBlock], locale: Locale) -> String {
        var parts: [String] = []
        for block in blocks {
            let heading = translate(
                "notice.license.heading_md",
                locale: locale,
                block.heading,
                block.licenseId
            )
            parts.append("### \(heading) (`\(block.licenseId)`)")
            parts.append(
                translate("notice.license.used_by", locale: locale, block.usedBy.joined(separator: ", "))
            )
            parts.append("")
            parts.append("```text")
            let text = block.text ?? translate("notice.license.text_missing", locale: locale)
            parts.append(contentsOf: text.components(separatedBy: .newlines))
            parts.append("```")
        }
        if parts.isEmpty {
            return "_\(translate("notice.license.empty", locale: locale))_"
        }
        return parts.joined(separator: "\n").trimmingCharacters(in: .newlines)
    }

    private func copyrightNoticeLine(company: NoticeCompanyConfig?, locale: Locale) -> String? {
        guard let company,
              let holder = companyHolder(company),
              let year = company.copyrightYear
        else {
            return nil
        }
        return translate("notice.copyright", locale: locale, String(year), holder)
    }

    private func offerOfSourceParagraphs(company: NoticeCompanyConfig?, locale: Locale) -> [String] {
        var lines = [translate("notice.offer.lead", locale: locale)]
        guard let company else {
            return lines
        }
        if let url = company.sourceDownloadURL?.trimmingCharacters(in: .whitespacesAndNewlines), !url.isEmpty {
            lines.append(translate("notice.offer.source_url", locale: locale, url))
        }
        if let email = company.contactEmail?.trimmingCharacters(in: .whitespacesAndNewlines), !email.isEmpty {
            lines.append(translate("notice.offer.contact", locale: locale, email))
        }
        if let holder = companyHolder(company), let year = company.copyrightYear {
            lines.append(translate("notice.offer.copyright", locale: locale, String(year), holder))
        }
        return lines
    }

    private func companyHolder(_ company: NoticeCompanyConfig) -> String? {
        if let holder = company.copyrightHolder?.trimmingCharacters(in: .whitespacesAndNewlines), !holder.isEmpty {
            return holder
        }
        if let org = company.organization?.trimmingCharacters(in: .whitespacesAndNewlines), !org.isEmpty {
            return org
        }
        return nil
    }

    private func escapeTableCell(_ value: String) -> String {
        value.replacingOccurrences(of: "|", with: "\\|")
    }

    private func translate(_ key: String, locale: Locale, _ args: String...) -> String {
        let template = localizedTemplate(key: key, locale: locale)
        return NoticeFormat.substitute(template, args)
    }

    private func localizedTemplate(key: String, locale: Locale) -> String {
        let moduleBundle = Self.defaultStringsBundle
        for bundle in localizationBundles(module: moduleBundle) {
            let localized = String(
                localized: String.LocalizationValue(stringLiteral: key),
                bundle: bundle,
                locale: locale
            )
            let english = NoticeEmbeddedCatalog.template(key: key, locale: Locale(identifier: "en"))
            if isJapanese(locale), localized == english, let japanese = NoticeEmbeddedCatalog.japanese[key] {
                return japanese
            }
            if localized != key, !localized.isEmpty {
                return localized
            }
        }
        return NoticeEmbeddedCatalog.template(key: key, locale: locale)
    }

    /// Host `stringsBundle` first, then package module for keys not overridden in the host.
    private func localizationBundles(module moduleBundle: Bundle) -> [Bundle] {
        if stringsBundle === moduleBundle {
            return [stringsBundle]
        }
        return [stringsBundle, moduleBundle]
    }

    private func isJapanese(_ locale: Locale) -> Bool {
        if locale.language.languageCode?.identifier == "ja" {
            return true
        }
        return locale.identifier.hasPrefix("ja")
    }
}

private enum NoticeFormat {
    static func substitute(_ template: String, _ args: [String]) -> String {
        var result = template
        for (index, value) in args.enumerated() {
            result = result.replacingOccurrences(of: "%\(index + 1)$s", with: value)
        }
        return result.replacingOccurrences(of: "%%", with: "%")
    }
}

/// Fallback when String Catalog / `.strings` are unavailable (unit tests, incomplete bundles).
private enum NoticeEmbeddedCatalog {
    private static let english: [String: String] = [
        "notice.title": "OSS Notice for %1$s",
        "notice.generated": "_Generated: %1$s_",
        "notice.intro":
            "This product includes open source software components listed below. "
            + "The full license texts are reproduced in the Licenses section.",
        "notice.copyright": "Copyright © %1$s %2$s. All rights reserved.",
        "notice.heading.components": "Components",
        "notice.heading.licenses": "Licenses",
        "notice.heading.offer": "Offer of Source Code",
        "notice.table.name": "Name",
        "notice.table.version": "Version",
        "notice.table.license": "License",
        "notice.table.copyright": "Copyright",
        "notice.license.used_by": "Used by: %1$s",
        "notice.license.heading_md": "%1$s",
        "notice.license.empty": "No license entries were generated.",
        "notice.license.text_missing": "(License text not available offline.)",
        "notice.offer.lead":
            "This product contains open source software. "
            + "Where required by the applicable license, you may obtain the corresponding source code.",
        "notice.offer.source_url": "Source code is available at %1$s.",
        "notice.offer.contact": "For questions about open source compliance, contact %1$s.",
        "notice.offer.copyright": "Copyright %1$s %2$s",
        "notice.generator": "Generated by %1$s %2$s."
    ]

    static let japanese: [String: String] = [
        "notice.title": "%1$s 向け OSS 告知",
        "notice.generated": "_生成日: %1$s_",
        "notice.intro": "本製品には、以下に列挙するオープンソースソフトウェアのコンポーネントが含まれます。ライセンス全文は「ライセンス」セクションに記載しています。",
        "notice.copyright": "著作権表示 © %1$s %2$s. 無断転載・複製を禁じます。",
        "notice.heading.components": "コンポーネント",
        "notice.heading.licenses": "ライセンス",
        "notice.heading.offer": "ソースコードの提供",
        "notice.table.name": "名前",
        "notice.table.version": "バージョン",
        "notice.table.license": "ライセンス",
        "notice.table.copyright": "著作権",
        "notice.license.used_by": "使用パッケージ: %1$s",
        "notice.license.heading_md": "%1$s",
        "notice.license.empty": "ライセンスエントリは生成されませんでした。",
        "notice.license.text_missing": "(オフラインではライセンス条項を確認できません。)",
        "notice.offer.lead": "本製品にはオープンソースソフトウェアが含まれます。適用されるライセンスで求められる場合、対応するソースコードを入手できます。",
        "notice.offer.source_url": "ソースコードは %1$s で入手できます。",
        "notice.offer.contact": "オープンソースのコンプライアンスに関するご質問は、%1$s までお問い合わせください。",
        "notice.offer.copyright": "著作権表示 %1$s %2$s",
        "notice.generator": "%1$s %2$s により生成しました。"
    ]

    static func template(key: String, locale: Locale) -> String {
        let lang = locale.language.languageCode?.identifier ?? locale.identifier
        if lang.hasPrefix("ja"), let value = japanese[key] {
            return value
        }
        return english[key] ?? key
    }
}

private struct NoticeLicenseBlock: Equatable {
    let licenseId: String
    let heading: String
    let usedBy: [String]
    let text: String?
}

private enum NoticeLicenseBlocks {
    struct Result {
        let blocks: [NoticeLicenseBlock]
    }

    static func build(
        packages: [NoticePackageRecord],
        extracted: [NoticeExtractedLicense]
    ) -> Result {
        var byId: [String: NoticeExtractedLicense] = [:]
        for lic in extracted {
            byId[lic.licenseId] = lic
        }

        var usedBy: [String: [String]] = [:]
        for pkg in packages {
            guard let spdx = pkg.licenseSpdx, !spdx.isEmpty else { continue }
            let label = "\(pkg.name) \(pkg.version)".trimmingCharacters(in: .whitespaces)
            for id in tokenizeLicenseIds(spdx) {
                usedBy[id, default: []].append(label)
            }
        }

        var blocks: [NoticeLicenseBlock] = []
        for (licenseId, users) in usedBy {
            let extractedInfo = byId[licenseId]
            let text = extractedInfo?.extractText.trimmingCharacters(in: .whitespacesAndNewlines)
            let heading = extractedInfo?.name.trimmingCharacters(in: .whitespacesAndNewlines)
            blocks.append(
                NoticeLicenseBlock(
                    licenseId: licenseId,
                    heading: (heading?.isEmpty == false ? heading! : licenseId),
                    usedBy: users.sorted(),
                    text: (text?.isEmpty == false ? text : nil)
                )
            )
        }
        blocks.sort { $0.licenseId < $1.licenseId }
        return Result(blocks: blocks)
    }

    private static func tokenizeLicenseIds(_ expression: String) -> [String] {
        let normalized = expression.replacingOccurrences(of: "(", with: " ").replacingOccurrences(of: ")", with: " ")
        let pattern = #"\s+(?:AND|OR)\s+|\s+WITH\s+"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return []
        }
        let normalizedNSString = normalized as NSString
        let full = NSRange(location: 0, length: normalizedNSString.length)
        let splitMarker = "\u{1E}"
        let marked = regex.stringByReplacingMatches(
            in: normalized,
            options: [],
            range: full,
            withTemplate: splitMarker
        )
        let parts = marked.components(separatedBy: splitMarker)
        var ids: [String] = []
        var seen: Set<String> = []
        for part in parts {
            let trimmed = part.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, !seen.contains(trimmed) else { continue }
            seen.insert(trimmed)
            ids.append(trimmed)
        }
        return ids
    }
}
