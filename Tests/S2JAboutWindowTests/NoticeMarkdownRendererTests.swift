import Foundation
import S2JAboutWindow
import Testing

private final class NoticeMarkdownRendererTestsBundleMarker: NSObject {}

@Suite("NoticeMarkdownRenderer")
struct NoticeMarkdownRendererTests {
    @Test func `renders english boilerplate`() throws {
        let data = try fixtureData(named: "FixtureNoticePayload")
        let payload = try JSONDecoder().decode(NoticePayload.self, from: data)
        let markdown = NoticeMarkdownRenderer().render(payload: payload, locale: Locale(identifier: "en"))
        #expect(markdown.contains("# OSS Notice for About Window Fixture"))
        #expect(markdown.contains("## Components"))
    }

    @Test func `renders japanese boilerplate`() throws {
        let data = try fixtureData(named: "FixtureNoticePayload")
        let payload = try JSONDecoder().decode(NoticePayload.self, from: data)
        let markdown = NoticeMarkdownRenderer().render(payload: payload, locale: Locale(identifier: "ja"))
        #expect(markdown.contains("## コンポーネント"))
        #expect(markdown.contains("About Window Fixture 向け OSS 告知"))
    }

    private func fixtureData(named name: String) throws -> Data {
        #if SWIFT_PACKAGE
            let bundle = Bundle.module
        #else
            let bundle = Bundle(for: NoticeMarkdownRendererTestsBundleMarker.self)
        #endif
        guard let url = bundle.url(forResource: name, withExtension: "notice.json") else {
            Issue.record("Missing fixture \(name).notice.json")
            return Data()
        }
        return try Data(contentsOf: url)
    }
}
