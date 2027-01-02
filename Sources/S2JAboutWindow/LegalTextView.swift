import SwiftUI

#if canImport(SwiftUI)
    /// プレーン長文のスクロール表示 (License および非 Markdown の Acknowledgements)。
    @available(macOS 15.0, iOS 18.0, *)
    public struct LegalTextView: View {
        private let content: LegalTextContent

        public init(content: LegalTextContent) {
            self.content = content
        }

        public var body: some View {
            ScrollView {
                Group {
                    switch content {
                    case let .plainText(text):
                        Text(text)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    case .empty:
                        Text(emptyMessage)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    case .loadFailed:
                        Text(loadFailedMessage)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding()
            }
        }

        private var emptyMessage: String {
            NSLocalizedString(
                "About.LegalText.Empty",
                bundle: Bundle.resourceBundle,
                comment: "Empty legal text document"
            )
        }

        private var loadFailedMessage: String {
            NSLocalizedString(
                "About.LegalText.LoadFailed",
                bundle: Bundle.resourceBundle,
                comment: "Failed to load legal text from bundle"
            )
        }
    }

    /// License / Acknowledgements の本文 (シートまたは navigation push)。
    @available(macOS 15.0, iOS 18.0, *)
    struct LegalTextDocumentScene: View {
        let kind: LegalTextKind
        let resourceName: String
        let resourceBundle: Bundle
        /// macOS シートでは閉じるボタンを表示。iOS の push では戻るボタンに任せ false。
        let showsCloseToolbar: Bool

        @Environment(\.dismiss) private var dismiss
        @State private var loadResult: LegalTextLoadResult?

        /// Acknowledgements (`notice.json`) のボイラープレート l10n用 (アプリ単位の English 等)。
        private var noticeLocale: Locale {
            NoticeDisplayLocale.resolve(
                hostBundle: resourceBundle,
                moduleBundle: Bundle.resourceBundle
            )
        }

        var body: some View {
            Group {
                if let loadResult {
                    documentBody(for: loadResult)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(sceneTitle)
            #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
            #endif
                .toolbar {
                    if showsCloseToolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(closeLabel) {
                                dismiss()
                            }
                        }
                    }
                }
                .task(id: taskIdentity) {
                    let locale = kind == .acknowledgements ? noticeLocale : Locale.current
                    loadResult = LegalTextLoader.load(
                        bundle: resourceBundle,
                        resourceName: resourceName,
                        kind: kind,
                        locale: locale,
                        stringsBundle: kind == .acknowledgements ? resourceBundle : nil
                    )
                }
        }

        private var taskIdentity: String {
            let localeId = kind == .acknowledgements ? noticeLocale.identifier : Locale.current.identifier
            return "\(kind.rawValue)-\(resourceName)-\(ObjectIdentifier(resourceBundle))-\(localeId)"
        }

        @ViewBuilder
        private func documentBody(for result: LegalTextLoadResult) -> some View {
            if LegalTextLoader.usesMarkdownRendering(kind: kind, result: result),
               case let .plainText(markdown) = result.content
            {
                MarkdownView(content: markdown, context: .legalDocument)
            } else {
                LegalTextView(content: result.content)
            }
        }

        private var sceneTitle: String {
            switch kind {
            case .license:
                NSLocalizedString(
                    "About.LegalText.Title.License",
                    bundle: Bundle.resourceBundle,
                    comment: "License sheet title"
                )
            case .acknowledgements:
                NSLocalizedString(
                    "About.LegalText.Title.Acknowledgements",
                    bundle: Bundle.resourceBundle,
                    comment: "Acknowledgements sheet title"
                )
            }
        }

        private var closeLabel: String {
            NSLocalizedString(
                "About.Close",
                bundle: Bundle.resourceBundle,
                comment: "Close button"
            )
        }
    }

    /// macOS 向けリーガル文書シート。
    @available(macOS 15.0, iOS 18.0, *)
    struct LegalTextDocumentSheet: View {
        let kind: LegalTextKind
        let resourceName: String
        let resourceBundle: Bundle

        var body: some View {
            NavigationStack {
                LegalTextDocumentScene(
                    kind: kind,
                    resourceName: resourceName,
                    resourceBundle: resourceBundle,
                    showsCloseToolbar: true
                )
            }
            #if os(macOS)
            .frame(minWidth: 520, minHeight: 560)
            #endif
        }
    }
#endif
