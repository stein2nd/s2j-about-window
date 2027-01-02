import Foundation
import S2JAboutWindow
import Testing

private final class LegalTextLoaderTestsBundleMarker: NSObject {}

private enum LegalTextLoaderTestsBundle {
    static var current: Bundle {
        #if SWIFT_PACKAGE
            Bundle.module
        #else
            Bundle(for: LegalTextLoaderTestsBundleMarker.self)
        #endif
    }
}

@Suite("LegalTextLoader")
struct LegalTextLoaderTests {
    private var testBundle: Bundle {
        LegalTextLoaderTestsBundle.current
    }

    @Test func `loads license via default extension order`() {
        let result = LegalTextLoader.load(
            bundle: testBundle,
            resourceName: "FixtureLicense",
            kind: .license
        )

        if case let .plainText(text) = result.content {
            #expect(text.contains("Sample bundled license"))
        } else {
            Issue.record("Expected plainText, got \(result.content)")
        }
        #expect(result.resolvedFileExtension == "txt")
    }

    @Test func `loads license with explicit txt preference`() {
        let result = LegalTextLoader.load(
            bundle: testBundle,
            resourceName: "FixtureLicenseAlt",
            kind: .license,
            preferredExtensions: ["txt"]
        )

        if case let .plainText(text) = result.content {
            #expect(text.contains("alternate txt"))
        } else {
            Issue.record("Expected plainText from txt")
        }
    }

    @Test func `empty license file returns empty`() {
        let result = LegalTextLoader.load(
            bundle: testBundle,
            resourceName: "FixtureLicenseEmpty",
            kind: .license
        )

        #expect(result.content == .empty)
    }

    @Test func `missing resource returns load failed`() {
        let result = LegalTextLoader.load(
            bundle: testBundle,
            resourceName: "FixtureMissingLicense",
            kind: .license
        )

        #expect(result.content == .loadFailed)
    }

    @Test func `loads acknowledgements markdown`() {
        let result = LegalTextLoader.load(
            bundle: testBundle,
            resourceName: "FixtureAcknowledgements.md",
            kind: .acknowledgements
        )

        if case let .plainText(text) = result.content {
            #expect(text.contains("OSS Notice"))
            #expect(text.contains("| Name | Version | License | Copyright |"))
        } else {
            Issue.record("Expected markdown acknowledgements text")
        }
        #expect(result.resolvedFileExtension == "md")
        #expect(LegalTextLoader.usesMarkdownRendering(kind: .acknowledgements, result: result))
    }

    @Test func `loads acknowledgements notice json`() {
        let result = LegalTextLoader.load(
            bundle: testBundle,
            resourceName: "FixtureNoticePayload",
            kind: .acknowledgements,
            locale: Locale(identifier: "en")
        )

        if case let .plainText(text) = result.content {
            #expect(text.contains("OSS Notice for About Window Fixture"))
        } else {
            Issue.record("Expected rendered notice markdown")
        }
        #expect(result.resolvedFileExtension == "notice.json")
        #expect(LegalTextLoader.usesMarkdownRendering(kind: .acknowledgements, result: result))
    }

    @Test func `notice json uses host strings bundle override`() {
        let result = LegalTextLoader.load(
            bundle: testBundle,
            resourceName: "FixtureNoticePayload",
            kind: .acknowledgements,
            locale: Locale(identifier: "en"),
            stringsBundle: testBundle
        )

        if case let .plainText(text) = result.content {
            #expect(text.contains("# Host override for About Window Fixture"))
        } else {
            Issue.record("Expected host-localized notice title")
        }
    }

    @Test func `notice json takes precedence over markdown sibling`() {
        let result = LegalTextLoader.load(
            bundle: testBundle,
            resourceName: "FixtureNoticePrefer",
            kind: .acknowledgements,
            locale: Locale(identifier: "en")
        )

        if case let .plainText(text) = result.content {
            #expect(text.contains("Prefer Notice JSON"))
            #expect(!text.contains("Legacy Markdown Only"))
        } else {
            Issue.record("Expected notice.json render")
        }
    }

    @Test func `license does not use markdown rendering`() {
        let result = LegalTextLoader.load(
            bundle: testBundle,
            resourceName: "FixtureLicense",
            kind: .license
        )

        #expect(!LegalTextLoader.usesMarkdownRendering(kind: .license, result: result))
    }
}
