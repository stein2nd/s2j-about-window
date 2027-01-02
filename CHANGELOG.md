# S2J About Window - CHANGELOG

## unreleased

## 3.1.0 - 2027-01-02

### Added

* **ADR-008**: 公開 `NoticePayload` / `NoticeMarkdownRenderer`、internal `NoticeDisplayLocale` — `LegalTextLoader` が `{name}.notice.json` を優先し表示時 Markdown 化 (フォールバック `.md` / `.txt`)。
* `notice.*` を `Bundle.module` の `en` / `ja` `Localizable.strings` に追加。
* テスト: `NoticeMarkdownRendererTests`、`LegalTextLoaderTests` 拡張、フィクスチャ `FixtureNotice*.notice.json`、ホスト `notice.*` オーバーライト用 `Tests/.../en.lproj/Localizable.strings`。
* `docs_mod/008-notice-runtime-l10n.md` と `docs_mod/archive/` — **ADR-008** 索引。

### Changed

* `LegalTextDocumentScene`: `NoticeDisplayLocale` + `.task(id:)` で Acknowledgements をアプリケーション言語変更時に再ロード。
* `NoticeCompanyConfig`: JSON snake_case ↔ Swift camelCase (`CodingKeys`)。Notice 系ソースを SwiftLint / SwiftFormat 準拠に整理。
* `LegalTextLoader.load(…, stringsBundle:)` と `NoticeMarkdownRenderer`: ホスト `resourceBundle` の `notice.*` を優先、未定義キーは `Bundle.module` にフォールバック。`NoticeDisplayLocale` はホストとモジュールの `localizations` を合わせて表示ロケールを決定。
* 仕様: [`legal_text_spec.md`](docs/legal_text_spec.md) §4.2.1、[`localization_spec.md`](docs/localization_spec.md) §3.2、`architecture` / `SPEC` / `status` / `specs` / `README` を **ADR-008** に同期 (ホストオーバーライト・`NoticeDisplayLocale` の `localizations` 説明を含む)。
* `scripts/apply-heading-tags.py`: `docs/**` / `docs_mod/**` を自動列挙 (`CHANGELOG.md` 除外)。
* `README.md`: `Package.swift` 依存例を `from: "3.1.0"`
* `package.json` / `package-lock.json` / `project.yml` / `docs/status.md`: **3.1.0** (`version:sync`)

### Fixed

* `NoticeDisplayLocale`: `resolve(hostBundle:moduleBundle:)` のフォールバック修正、`moduleBundle` を呼び出し側から明示 (コンパイルエラー解消)。`trailing_newline` (SwiftLint)。

## 3.0.25 - 2026-12-31

### Changed

* `@s2j/docs-linter`: **^1.0.40** → **^1.0.44** (`package-lock.json` 再生成)
* `README.md`: `Package.swift` 依存例を `from: "3.0.25"`
* `package.json` / `package-lock.json` / `project.yml` / `docs/status.md`: **3.0.25**

## 3.0.24 - 2026-12-26

### Added

* `docs/localization_spec.md`: About / License / Acknowledgements のローカライズ・翻訳指針 (UI ラベルと本文、生成との分離、About 前置きの切り出し)。`docs_mod/localization_spec.md` は正本への索引
* `README.md`: **Generation Pipeline** (ホスト CI での `ACKNOWLEDGEMENTS.md` 生成と本ライブラリの表示責務、Mermaid、Syft → Acknowledgements ツール表)。**Localization** 直下に About / License / Acknowledgements 向け翻訳ガイド

### Changed

* `docs/legal_text_spec.md` §5.3: 本文の翻訳方針は `localization_spec.md` を正本とする旨を追記
* `docs/specs.md` / `docs/overview.md`: `localization_spec.md` の説明とリンクを更新
* 仕様一式: 利用側の「上書き」表記を **オーバーライト** に統一 (`SPEC.md` / `SPEC_CICD.md` / `SPEC_STRUCTURE.md` / `about_header_panel_spec.md` / `status.md`)
* `README.md`: `Package.swift` 依存例を `from: "3.0.24"`
* `package.json` / `package-lock.json` / `project.yml` / `docs/status.md`: **3.0.24** (`version:sync`)

## 3.0.23 - 2026-12-20

### Added

* `scripts/sync-package-lock-version.mjs`: `package-lock.json` ルートの `version` / `packages[""].version` を `package.json` に追随 (Syft / Acknowledgements 向け)

### Changed

* `scripts/sync-package-version.mjs`: `version:sync` / `version:check` で上記 lock 同期・検証
* `docs/SPEC_CICD.md`: **§3.12.1** `version:*` の lock 追随を追記
* `README.md`: `Package.swift` 依存例を `from: "3.0.23"`
* `package.json` / `package-lock.json` / `project.yml`: **3.0.23** (`version:sync`)

## 3.0.22 - 2026-12-20

### Added

* `scripts/build-index-for-periphery.sh` と `npm run lint:build-index-for-periphery`: Periphery 用 Index Store を `xcodebuild` で生成 (`.periphery.yml` の project / 先頭 Scheme。Cozy Brew 横展開)。`lint:swift` の Periphery 直前に実行

### Changed

* `LICENSE`: GPL テンプレートの著作権プレースホルダを、著者名に置換
* `package.json`: `lint:swift` に `lint:build-index-for-periphery` を挿入
* `README.md` — `Package.swift` 依存例を `from: "3.0.22"`
* `package.json` / `package-lock.json` / `project.yml`: **3.0.22**

## 3.0.21 - 2026-12-18

### Changed

* `scripts/swift-deps.sh`: リモート tag の **`vX.Y.Z` / `X.Y.Z` 両対応**、`check` / `update` 共通の semver ソートと表示用 **`v` 除去**、`from:` への書き込みも v なし、`branch:` 依存でも `latest tag:` を常に表示 ([SPEC_CICD.md](./docs/SPEC_CICD.md) §3.11.1)
* `docs/SPEC_CICD.md`: 新設 **§3.11.1**、**§3.12.2** (`check-release-working-tree` / `release-commit-lib`)、**§3.12.4** (`spm-pin-diff` 挙動)
* `docs/SPEC.md` / `docs/specs.md` / `docs/status.md` / `docs/SPEC_STRUCTURE.md` / `README.md` (Building and Testing): 上記と `swift:pin-diff` への参照
* `README.md` — `Package.swift` 依存例を `from: "3.0.21"`
* `package.json` / `package-lock.json` / `docs/status.md` / `project.yml`: **3.0.21** (`version:sync`)

## 3.0.20 - 2026-12-18

### Added

* `scripts/sync-package-version.mjs`、`release-milestones.sh`、`spm-pin-diff.sh`、`release-commit-lib.sh`、`refresh-committed-xcodeproj.sh`、`check-release-working-tree.sh` と対応する `npm run version:*` / `release:*` / `swift:pin-diff` (Cozy Brew 横展開。Ack、`.app` zip なし)
* `scripts/build-release.sh`: 成功後に `refresh-committed-xcodeproj.sh` を実行

### Changed

* `docs/SPEC_CICD.md`: **§3.12** バージョン同期・リリース・マイルストーン、**§3.10** 後処理、**§3.9** / **§7** 追記
* `docs/SPEC.md` / `docs/specs.md` / `docs/SPEC_STRUCTURE.md` / `docs/status.md` / `README.md`: 上記スクリプトと **§3.12** への参照
* `README.md` — `Package.swift` 依存例を `from: "3.0.20"`
* `package.json` / `package-lock.json`: **3.0.20**

## 3.0.19 - 2026-12-18

### Added

* `scripts/lint-periphery.sh`: Periphery を **Xcode toolchain** / IndexStore 固定で実行 (`DEVELOPER_DIR`、`DYLD_LIBRARY_PATH`、`env -u TOOLCHAINS`)。`swift-quality` CI と同型

### Fixed

* `scripts/swift-deps.sh`: 外部 `.package` なしリポ ([S2J Maintenance Store](https://github.com/stein2nd/s2j-maintenance-store) 等) 向け: `check` は終了 **0**、`install` は `Package.resolved` 非生成でも成功

### Changed

* `package.json`: `lint:periphery` を `./scripts/lint-periphery.sh` 経由に変更 (swiftly PATH による終了 **133** 等を回避)
* `docs/SPEC_CICD.md`: **§2.5.4** Periphery と swiftly (ローカル)、**§3.11** 依存なしリポの `check` / `install`、**§3.9** コマンド表の Periphery 行
* `README.md` — `Package.swift` 依存例を `from: "3.0.19"`
* `package.json` / `package-lock.json`: **3.0.19**

## 3.0.18 - 2026-12-17

### Added

* `.github/workflows/swift-quality.yml`: ジョブ `lint-swift` (`npm run lint:swift`)。`version-check` は載せず静的解析のみ (Cozy Brew / CLI Manager のアプリケーション向け構成をライブラリ用に分離)
* `scripts/swift-deps.sh` と `npm run swift:ncu` / `swift:ncu:update` / `swift:install`: SPM 依存の確認・更新 ([S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) 横展開。`xcrun swift`、`project.yml` から Xcode `Package.resolved` 同期、reset 失敗時の続行、`SWIFT_DEPS_SKIP_RESET`)

### Changed

* **SPM (テスト依存):** `swift-snapshot-testing` **1.19.7**、`ViewInspector` **0.10.5** (`Package.swift` / `Package.resolved`)
* GitHub Actions: `update-snapshots.yml` を廃止し **`record-ui-snapshots.yml`** (Record UI Snapshots / ジョブ **`record-macos`**) に統一。artifact **`ui-snapshot-references`**
* `docs/SPEC_CICD.md` (§1.3〜1.6、§2.5〜2.6、§3.9、§3.11、§7)、`docs/SPEC.md`、`docs/status.md`、`docs/specs.md`、`docs/SPEC_STRUCTURE.md`、`README.md`: 4ワークフロー構成、品質ゲート、スナップショット記録経路、`swift:ncu*` を反映
* `AboutViewSnapshotTests.swift`: 参照 PNG 記録ワークフロー名のコメントを `record-ui-snapshots` / `record-macos` に更新
* `LICENSE`: GPL 対話モードの著作権表示をプロジェクト名に合わせて更新
* `README.md` — `Package.swift` 依存例を `from: "3.0.18"`
* `package.json` / `package-lock.json`: **3.0.18**

## 3.0.17 - 2026-12-16

### Fixed

* iOS — About から License / Acknowledgements を **ネスト `.sheet`** ではなく **`navigationDestination` で push** 表示 (`LegalTextDocumentScene` / `AboutView`)。`NavigationStack` 上の About で PosterBoard 等が不安定になる事象を回避。macOS は従来どおり `.sheet`

### Changed

* `docs/legal_text_spec.md` §3 / §4〜5、`docs/architecture.md`、`docs/SPEC.md`、`docs/status.md`、`about_header_panel_spec.md`、`README.md` — 上記の表示分岐を反映
* `README.md` — `Package.swift` 依存例を `from: "3.0.17"`
* `package.json` / `package-lock.json`: **3.0.17**

## 3.0.16 - 2026-12-16

### Added

* `scripts/build-release.sh` — `S2JAboutWindow-macOS` の **Release** Framework を `build/DerivedData` にビルド (Cozy Brew の `install-applications.sh --build-only` 同型)
* `package.json` — `build:release` / `build:release:clean`

### Changed

* `project.yml` — `defaultConfig: Release`、明示的 `configs`、`LastUpgradeCheck` (xcodegen 再生成後も command-line デフォルト構成を維持)
* `docs/SPEC_CICD.md` §3.9〜3.10、`docs/SPEC.md`、`docs/status.md` — Release ビルド手順と `lint:build` との役割分担
* `README.md` — Development「Building and Testing」を拡充、`Package.swift` 依存例を `from: "3.0.16"`
* `package.json` / `package-lock.json`: **3.0.16**、`@s2j/docs-linter` **^1.0.40**

## 3.0.15 - 2026-11-26

### Fixed

* `project.yml` — リソースを `sources` + `buildPhase: resources` に移行し、無効だったターゲット `resources:` を削除 (XcodeGen v2.49の Unknown key 警告解消。`SampleApp` に `SampleResources` が同梱されるよう修正)

### Changed

* `docs/SPEC.md` §4.3: XcodeGen リソース記述と iOS スキーム実行先の運用を明記
* Issue [#18](https://github.com/stein2nd/s2j-about-window/issues/18) — GitHub 上 Close (About ヘッダーパネル: classic / build / `primaryLink`。実装 v3.0.11)
* docs — [s2j-cozy-brew](https://github.com/stein2nd/s2j-cozy-brew) でのホスト表示確認を `docs/status.md` (受け入れ `[x]`、46項) と `about_header_panel_spec.md` に記録
* `README.md` — `Package.swift` 依存指定を `from: "3.0.15"`
* `package.json` / `package-lock.json`: 3.0.15

## 3.0.14 - 2026-11-24

### Fixed

* CI `Swift Test` — `build-release` 独立ジョブを廃止し `test-macos` に `swift build -c release` を統合。1実行あたり `macos-26` を最大2台に抑え、ランナー未取得キャンセルを回避

### Changed

* `.github/workflows/swift-test.yml` — `concurrency` (`cancel-in-progress`) で同一 ref の連続 push を抑止
* `docs/SPEC_CICD.md`: 2ジョブ構成とリリースビルド統合を反映
* `README.md` — `Package.swift` 依存指定を `from: "3.0.14"`
* `package.json` / `package-lock.json`: 3.0.14

## 3.0.13 - 2026-11-24

### Fixed

* `project.yml` — macOS / iOS で同一だった `PRODUCT_BUNDLE_IDENTIFIER` をプラットフォーム別 (`…-macOS` / `…-iOS`) に分離。Xcode で iOS ターゲットの Signing が **macOS** と表示される問題を解消 (`s2j-source-list` と同型)

### Changed

* docs — 開発用 XcodeGen プロジェクトの **シミュレータ／署名なし** 方針を `SPEC.md` §4.3 / `architecture.md` / `SPEC_CICD.md` に明記 (iOS `CODE_SIGNING_ALLOWED: NO` の記述を実装に同期)
* `docs/SPEC.md` §4.3: 開発用 `.xcodeproj` の Bundle ID はプラットフォーム別である旨を追記
* `project.yml` — iOS フレームワーク／テストに `CODE_SIGN_IDENTITY: ""`、`DEFINES_MODULE` / バージョン項目を追加 (`xcodegen generate` 再実行が必要)
* `README.md` — `Package.swift` 依存指定を `from: "3.0.13"`
* `package.json` / `package-lock.json`: 3.0.13

## 3.0.12 - 2026-11-24

### Fixed

* CI `test-macos` — `AboutViewSnapshotTests` 3件の参照 PNG を **macos-26** (`Update Snapshots` ワークフロー) で再記録 (ローカル記録との描画差分を解消し、Codecov アップロードまで復旧)
* `update-snapshots.yml` — `testAboutViewClassicHorizontalSnapshot_light.1.png` の生成確認を追加
* `Package.swift` — テストターゲット `exclude: ["__Snapshots__"]` (SPM の unhandled 警告)

### Changed

* `README.md` — `Package.swift` 依存指定を `from: "3.0.12"`
* `package.json` / `package-lock.json`: 3.0.12

## 3.0.11 - 2026-11-24

### Added

* Issue `#18` — `AboutHeaderStyle` / `AboutHeaderOptions` (`classicHorizontal`、ビルド番号、`primaryLink`、accessory 画像、`supportIdentifier`)
* `AboutView` / `AboutWindow.showAboutWindow` / `aboutSheet` / `aboutPopover` の `headerOptions` 引数 (デフォルト `.default` で後方互換)
* `AboutWindow.showAboutWindow` の `contentSize` で host が初期ウィンドウサイズを指定可能
* `AboutViewModel.buildNumber` / `Bundle.buildNumber` (`CFBundleVersion`)
* ローカライズキー `About.SupportIdentifier.Prefix` (en / ja / Base)
* `AboutHeaderOptionsTests` (Swift Testing)、`testAboutViewClassicHorizontalSnapshot_light` 参照 PNG

### Changed

* `AboutView` — バージョン行を `About.Version` ローカライズ + 任意ビルド表示、iOS compact 時は classic を縦にフォールバック、下段アクションの狭幅縦積み
* `README.md` — API Reference に `AboutHeaderOptions` / `headerOptions`、`Package.swift` の `from: "3.0.11"`
* 仕様 — `docs/about_header_panel_spec.md` を `docs_mod/` から確定版に移行 (`docs/specs.md` / `docs/SPEC.md` §11.2 / `docs_mod/` 索引、`scripts/apply-heading-tags.py` の `TARGETS` 追加)
* docs — `docs/status.md` に Issue `#18` 完了条件チェックリスト (10/10)、`docs/architecture.md` に `AboutHeaderOptions.swift` を追記
* Snapshot — `AboutView` デフォルト表示の参照画像をバージョン行変更に合わせて更新 (classic 用 PNG を追加)
* `package.json` / `package-lock.json`: 3.0.11

## 3.0.10 - 2026-11-22

### Added

* `AboutContentView` / `AboutContentFormat` — About 本文の Markdown / JSON (整形) / RTF 表示 (`.automatic` は推定、不正 JSON は Markdown にフォールバック)
* 公開 `AboutContentType` (`automatic` / `markdown` / `json` / `rtf`) と `effective(for:requested:)`
* `AboutView` / `AboutWindow` / `aboutSheet` / `aboutPopover` の `contentType` 引数 (デフォルト `.automatic`)
* `AboutViewModel.effectiveContentType` — 実効の表示形式
* `AboutContentFormatTests` (Swift Testing)

### Changed

* docs (`SPEC.md`, `architecture.md`, `status.md`, `legal_text_spec.md`) — Should コンテンツ形式と `AboutContentType` / `contentType` を反映
* `README.md` — API Reference と `Package.swift` 依存指定を v3.0.10に更新
* `package.json` / `package-lock.json`: 3.0.10に更新

## 3.0.9 - 2026-11-22

### Fixed

* iOS `aboutSheet` (`Extensions.swift`) — シート UI を `aboutSheetNavigationChrome(isPresented:about:)` に整理。`AboutView` をクロージャで渡し SwiftLint `function_parameter_count` を満たす (View 直下 `.sheet` / ViewInspector 挙動は不変)
* ローカル品質ゲート — `Extensions.swift` / `AboutViewSnapshotTests.swift` を SwiftFormat 準拠に整形

### Changed

* docs (`SPEC.md`, `architecture.md`, `status.md`) — `aboutSheetNavigationChrome` と v3.0.9の整理を仕様に反映
* `README.md` の `Package.swift` 依存指定を v3.0.9に更新
* `package.json` / `package-lock.json`: 3.0.9に更新

## 3.0.8 - 2026-11-22

### Fixed

* iOS `aboutSheet` (`Extensions.swift`) — `aboutSheetNavigationContent` にシート UI を集約し、View 直下の `.sheet` に変更 (ViewInspector / CI `test-ios`)
* `AboutSheetInspectorTests` — `inspect().color().sheet()` で `AboutView` を検証するよう修正

### Changed

* docs (`SPEC.md`, `architecture.md`, `SPEC_CICD.md`, `status.md`, `docs_mod/status.md`, `README.md`) — 上記実装と ViewInspector 制約を仕様と README に反映
* `README.md` の `Package.swift` 依存指定を v3.0.8に更新
* `package.json` / `package-lock.json`: 3.0.8に更新

## 3.0.7 - 2026-11-22

### Fixed

* macOS `test-macos`: `macos-26` CI 向けスナップショット参照 PNG を更新。CI は `record: .never`、ローカル `swift test` は `XCTSkip` (`FORCE_SNAPSHOT_TESTS=1` で実行可)
* `update-snapshots`: 記録モード時の終了コードを許容し、ワークフローが途中失敗しないよう調整
* iOS `test-ios`: XcodeGen の `S2JAboutWindowTests-iOS` に ViewInspector をリンク。`AboutViewSnapshotTests` / `__Snapshots__` を iOS ターゲットから除外 (Snapshot は macOS SPM CI のみ)
* iOS `aboutSheet`: カスタム `ViewModifier` 内の `.sheet` をやめ、View 直下の `.sheet` に変更。ViewInspector の `AboutSheetInspectorTests` が `Host does not have 'sheet' modifier` で失敗しないように修正

### Changed

* `project.yml` — テスト用 SPM に `swift-snapshot-testing` (macOS テスト) と ViewInspector (iOS テスト) を追加
* `README.md` の `Package.swift` 依存指定を v3.0.7に更新
* `package.json` / `package-lock.json` — v3.0.7
* `docs/SPEC.md` / `docs/SPEC_CICD.md` / `docs/architecture.md` / `docs/status.md` — テスト分担 (`test-macos` / `test-ios` / `update-snapshots`) と `project.yml` を同期

## 3.0.6 - 2026-11-21

### Added

* `Tests/.../AboutViewSnapshotTests.swift` — macOS: `AboutView` / `MarkdownView` の画像スナップショット (`swift-snapshot-testing`、`__Snapshots__/`)
* `Tests/.../AboutSheetInspectorTests.swift` — iOS: `aboutSheet` 内 `AboutView` の ViewInspector 検証

### Changed

* `README.md` の `Package.swift` 依存指定を v3.0.5→ v3.0.6に更新
* `AboutViewTests.swift` — Snapshot 用プレースホルダを削除 (`AboutViewSnapshotTests` に集約)
* `Package.swift` / `Package.resolved` — テストターゲットに `swift-snapshot-testing` と ViewInspector を追加 (ライブラリ製品には非同梱)
* `docs/status.md` — Snapshot / UI テストチェックリスト **100%** (2/2)、全体進捗を同期
* `docs/SPEC.md` §8・§10・§11、`docs/architecture.md`、`docs/SPEC_CICD.md`、`docs/specs.md`、`README.md`、`docs/legal_text_spec.md`、`docs_mod/status.md` を Snapshot / ViewInspector 実装に同期

## 3.0.5 - 2026-11-21

### Added

* `Preview Content/` (`AboutPreview.md`、`MarkdownPreview.md`) — Xcode Canvas 用サンプル Markdown
* `Sources/S2JAboutWindow/PreviewContent.swift` — `#if DEBUG` でプレビュー本文をファイルから読み込み
* `docs/status.md` — 開発体験チェックリストを **100%** (1/1)、機能一覧・スナップショットを同期

### Changed

* `README.md` の `Package.swift` 依存指定を v3.0.4→ v3.0.5に更新
* `AboutView_Previews` / `MarkdownView_Previews` が `Preview Content` の Markdown を表示するよう更新
* `project.yml` — `S2JAboutWindow-macOS` / `iOS` に `DEVELOPMENT_ASSET_PATHS: "Preview Content"`
* `README.md` — 開発環境に `xcode:generate` と Canvas 手順、`Preview Content/` の説明を追記
* `docs/SPEC.md` / `docs/architecture.md` / `docs/SPEC_CICD.md` / `docs/legal_text_spec.md` / `docs/specs.md` を Preview Content 実装に同期

## 3.0.4 - 2026-11-20

### Added

* `docs/status.md` に **機能一覧** と **100% 完了条件チェックリスト** (Acknowledgements 同型、`[x]` / `[ ]`、集計行と §ゲート外)

### Changed

* `README.md` の `Package.swift` 依存指定を v3.0.3→ v3.0.4に更新
* `docs/status.md` — 目的節にチェックリスト追跡を追記。最終更新日を同期
* `docs/specs.md` クイック参照 — `status.md` の100%節 (`` `{@status:s100}` ``) へのリンクと箇条書き表記を整理
* `package.json` / `package-lock.json` — `@s2j/docs-linter` を `^1.0.34` に更新し lockfile を再生成

## 3.0.3 - 2026-11-16

### Added

* `docs/status.md` — 実装状況の入口 (カテゴリー別スナップショット・短期 Backlog。詳細は `SPEC.md` §10・§11に委譲)
* `scripts/apply-heading-tags.py` と `npm run docs:heading-tags` — 仕様 Markdown の ATX 見出しに横断参照タグ `` `{@<doc>:<suffix>}` `` を付与
* `docs/specs.md` に見出しタグ規約 (v0.1) — 形式、`CHANGELOG.md` を除く対象、リンク用 `<a id>` は手動

### Changed

* `README.md` の `Package.swift` 依存指定を v3.0.2→ v3.0.3に更新
* `docs/SPEC_STRUCTURE.md` §4.1を実在ファイルのみの表に整理し、`status.md` を追加
* 主要 `docs/*.md` および `docs_mod/*.md` の見出しに横断参照タグを付与
* `docs/specs.md` の索引・クイック参照に `status.md` と見出しタグ節を追記
* `README.md` の日本語見出し・ローカルテスト節の表記を整理 (textlint 向け)
* `.textlintrc.json` を `@s2j/docs-linter` の base プリセットと `preset-wp-docs-ja` に合わせて更新
* `CHANGELOG.md` 既存リリース節の表記を textlint 向けに統一 (バージョン区間の矢印表記など)

## 3.0.2 - 2026-11-14

### Changed

* `README.md` の `Package.swift` 依存指定を v3.0.1→ v3.0.2に更新
* `docs/SPEC.md` / `docs/overview.md` / `docs/architecture.md` を v3.0.x 実装に同期 (最小 OS macOS v15 / iOS v18、Textual、`LegalText*`、Issue #17完了、Markdown 描画の記述更新)
* `docs/SPEC_CICD.md` を現行 CI に同期 (`docs-lint.yml`、`@s2j/docs-linter`、Runner `macos-26` / `ubuntu-24.04`)
* `docs/legal_text_spec.md` の公開 API、実装フェーズをコードベースに合わせて更新 (`LegalTextLoadResult`、v3.0.1折り返し)
* `docs/specs.md` の legal_text 一行に Issue #17完了を追記
* `scripts/test-local.sh` の `IOS_VERSION` デフォルトを `18.0` に変更 (`Package.swift` と一致)
* `package.json` の `lint:docs` に `docs/*.md` を明示し、`lint:swift` の前に `xcode:generate` を実行するよう整理

## 3.0.1 - 2026-11-13

### Changed

* `MarkdownView` の legal 文書表示に Textual `overflowMode(.wrap)` を適用 (`Sources/S2JAboutWindow/MarkdownView.swift`)
* `README.md` の `Package.swift` 依存指定を v3.0.0→ v3.0.1に更新し、フェンス付きライセンス全文の折り返し表示を追記 (`docs/legal_text_spec.md` と同期)

### Fixed

* Acknowledgements シート内の Markdown コードブロック (onot の `` ```text `` ライセンス全文) で横スクロールが必要になる問題を修正

## 3.0.0 - 2026-11-13

### Added

* [Textual](https://github.com/gonzalezreal/textual) 依存による `MarkdownView` の再実装 (`StructuredText`) — GFM 表・コードブロック・長文 Acknowledgements (onot 形式) に対応
* テストフィクスチャ `FixtureAcknowledgements.md` に onot 生成サンプル (`host-sbom`) を同梱

### Changed

* **Breaking:** 最小 OS を macOS v15.0 / iOS v18.0に引き上げ (`Package.swift`、`project.yml`、公開 API の `@available`)
* `README.md` の `Package.swift` 依存指定を v2.0.14→ v3.0.0に更新し、Markdown 節を Textual 前提に更新 (表対応、リモート画像は非推奨)
* `project.yml` に Textual (SPM) を追加、`docs/architecture.md` / `docs/legal_text_spec.md` を同期
* ユニットテスト (`AboutViewTests`、`LegalTextLoaderTests`) を上記実装に合わせて更新

### Fixed

* `AboutViewModel.loadDefaultContent()` で `String(contentsOfFile:encoding: .utf8)` を使用 (macOS v15 / iOS v18で `init(contentsOfFile:)` 非推奨への対応)

### Removed

* `MarkdownView.markdownBlocks(from:)` と `AttributedString(markdown:)` ベースの手動ブロック分割

## 2.0.14 - 2026-11-09

### Changed

* `README.md` の `Package.swift` 依存指定を v2.0.13→ v2.0.14に更新

### Fixed

* `LegalTextLoaderTests` のテスト用リソースを拡張子付き (`.txt`) に統一し、Xcode / GitHub Actions `test-ios` で拡張子なしファイルがバンドルされず `LegalTextLoader` 関連テストが失敗する問題を修正

## 2.0.13 - 2026-11-09

### Added

* バンドル同梱の License / Acknowledgements を About からシート表示 ([Issue #17](https://github.com/stein2nd/s2j-about-window/issues/17)) — `LegalTextLoader`、`LegalTextView`、`AboutView` フッターボタン、`AboutWindow` / `aboutSheet` / `aboutPopover` のオプション引数
* 仕様書 [`docs/legal_text_spec.md`](docs/legal_text_spec.md) と検討記録 `docs_mod/`
* `LegalTextLoader` 向け Swift Testing (`LegalTextLoaderTests`) とテスト用リソース
* リーガルテキスト用ローカライズキー (en / ja / Base)
* macOS `SampleApp` 用 `SampleResources/LICENSE` と README の組込み例・`MarkdownView` のサポート範囲の明記

### Changed

* `README.md` の `Package.swift` 依存指定を v2.0.12→ v2.0.13に更新
* `README.md` API 説明を License 引数・`LegalTextLoader` に合わせて更新
* `docs/architecture.md`、`docs/specs.md`、`docs/SPEC.md` Backlog、`docs/overview.md` (共通仕様リンク) をリーガルテキスト機能に合わせて更新
* `project.yml` に `SampleApp` リソースとユニットテストの `Tests/.../Resources` を追加
* `Package.swift` のテストターゲットにリソース同梱を設定

### Fixed

* Xcode ビルド時に `LegalTextLoaderTests` が `Bundle.module` を参照して失敗する問題を修正 (SPM / Xcode 両対応のバンドル取得)

## 2.0.12 - 2026-11-08

### Changed

* `README.md` の `Package.swift` 依存指定を v2.0.11→ v2.0.12に更新

### Fixed

* `MarkdownView` で段落や箇条書きが1行に潰れる問題を修正 (ブロックごとに `Text` を並べて表示)

## 2.0.11 - 2026-11-08

### Added

* `package.json` に Swift 向け npm スクリプトを追加 (`lint:swiftlint`、`lint:swiftformat`、`lint:periphery`、`format:swift`、`profile:swift`、`lint:build`、`analyze:swift`、`lint:swift`)
* Swift リンター／フォーマッター用の設定ファイルを追加 (`.swiftlint.yml`、`.swiftformat`、`.swift-version`、`.periphery.yml`)
* `project.yml` に macOS サンプル・アプリケーション `SampleApp` ターゲットとスキームを追加

### Changed

* `.gitignore` に `build/` を追加し、xcodebuild がリポジトリ直下に作る出力を除外
* GitHub Actions (`docs-lint.yml`) の `actions/setup-node` を v4→ v5に更新し、Runner を `ubuntu-24.04` に固定
* `docs/SPEC_CICD.md` の Docs Lint CI 記述を上記に合わせて更新

* 最小 OS を macOS v14.6 / iPadOS v17.6にそろえた (`Package.swift`、`project.yml`、`README.md`)
* `README.md` の `Package.swift` 依存指定を v2.0.10→ v2.0.11に更新
* Swift ソースを SwiftFormat で整形し、SwiftLint / Periphery が通るよう調整
* `SampleApp.swift` の macOS サンプルをビルド可能な形に整理
* Xcode 用 `project.yml` のデプロイターゲットを SPM、テストターゲットと一致させた (従来 macOS v12.0 / iOS v17.0表記を整理)

### Fixed

* `lint-docs` の Node.js v20非推奨および `ubuntu-latest` 移行予告の Annotation を解消

* `.swiftformat` で `build`、`.build`、`DerivedData` 等を除外し、`lint:swiftformat` が Xcode 生成物を検査して失敗しないようにした
* iOS フレームワーク／ユニットテストターゲットで `CODE_SIGNING_ALLOWED=NO` とし、ローカル Xcode ビルド時の署名、Ad Hoc 関連エラーを回避

## 2.0.10 - 2026-11-06

### Changed

* GitHub Actions (`swift-test.yml`) の `actions/upload-artifact` を v5→ v6に更新
* `README.md` の `Package.swift` 依存指定を v2.0.9→ v2.0.10に更新
* `docs/SPEC_CICD.md` の CI 記述を上記に合わせて更新

### Fixed

* `test-ios` / `build-release` の Node.js v20非推奨 Annotation (`upload-artifact@v5`) を解消

## 2.0.9 - 2026-11-06

### Changed

* GitHub Actions (`swift-test.yml`、`docs-lint.yml`) の JavaScript アクションを Node.js v24対応版に更新
    * `actions/checkout@v5`
    * `actions/upload-artifact@v5`
    * `codecov/codecov-action@v7` (`file` → `files`)
    * Docs Lint の Node.js を v20→ v24に変更
* `README.md` の `Package.swift` 依存指定を v2.0.8→ v2.0.9に更新
* `docs/SPEC_CICD.md` の CI 記述を上記に合わせて更新

### Fixed

* GitHub Actions の Node.js v20非推奨 Annotation を解消

## 2.0.8 - 2026-11-06

### Changed

* `@s2j/docs-linter` を ^1.0.26→ ^1.0.32に更新
* `README.md` の `Package.swift` 依存指定を v2.0.7→ v2.0.8に更新
* `package.json` に `overrides` を追加し、間接依存の `glob` / `minimatch` を修正版に固定

### Fixed

* `npm install` 時に報告されていた moderate severity vulnerabilities (5件) を解消

## 2.0.7 - 2026-10-02

### Changed

* `@s2j/docs-linter` を ^1.0.23→ ^1.0.26に更新
* `README.md` の `Package.swift` 依存指定を v2.0.6→ v2.0.7に更新
* `.vscode/settings.json` で `json.schemaDownload.enable` を有効化

### Fixed

* 非推奨の `npm.enableScriptExplorer` を削除 (NPM Script Explorer は Explorer の Views から利用できる)

## 2.0.6 - 2026-08-31

### Changed

* `@s2j/docs-linter` を ^1.0.22→ ^1.0.23に更新
* `README.md` の `Package.swift` 依存指定を v2.0.3→ v2.0.6に更新

## 2.0.5 - 2026-08-10

### Changed

* `@s2j/docs-linter` を ^1.0.21→ ^1.0.22に更新
* npm の install scripts 許可として `allowScripts` に `@s2j/docs-linter` を追加 (バージョン非固定)

## 2.0.4 - 2026-07-23

### Changed

* `lint:docs` の対象に `CHANGELOG.md` を追加
* `@s2j/docs-linter` を ^1.0.18→ ^1.0.21に更新
* `README.md` の `Package.swift` 依存指定を v2.0.2→ v2.0.3に更新

### Fixed

* npm v12+ で `npm install` が Git 依存の取得禁止 (`EALLOWGIT`) により失敗する問題を修正
    * `.npmrc` に `allow-git=all` を追加 (`@s2j/docs-linter` の間接 GitHub 依存に対応)
    * `legacy-peer-deps=true` を追加

## 2.0.3 - 2026-06-11

### Fixed

* GitHub Actions の `test-macos` / `build-release` が Swift v6.2.4で失敗する問題を修正
    * macos-26上の Xcode v26.3は Swift v6.2.4のため、CI ツールチェーンを Xcode v26.5 (Swift v6.3.2+) に統一
    * `test-ios` と同様の Xcode Force-select ステップを `test-macos` / `build-release` に追加
    * ツールチェーン確認で Swift v6.2系を検出した場合に fail するガードを全 job に追加

## 2.0.2 - 2026-06-11

### Changed

* `project.yml` の Project Format を Xcode v26.3相当に更新
    * `xcodeVersion` を v26.5→ v26.3に変更
    * `projectFormat: xcode16_3` を追加 (生成される `objectVersion` を90に)
* GitHub Actions (`swift-test.yml`) を Swift v6.3 / Xcode v26.3+ 向けに更新
    * runner を `macos-latest` → `macos-26` に変更
    * 全 job の Xcode バージョンを `26.3` に固定
    * Swift v6.2系 Xcode へのフォールバック (16.4.0等) を削除
    * ツールチェーン確認ステップ (`swift --version`) を追加
* `README.md` のバッジ表示を調整 (Swift バッジの位置変更、iOS 表記を iPadOS に修正)

## 2.0.1 - 2026-06-11

### Changed

* Swift v6.3.x に対応
    * `Package.swift` の `swift-tools-version` を v6.3に更新
    * `project.yml` の `SWIFT_VERSION` を v6.3、`xcodeVersion` を v26.5に更新
* Swift v6の並行性チェックに対応
    * `AboutWindow`、`AboutViewModel`、テストクラスに `@MainActor` を追加
* `README.md` に Xcode、macOS、iOS のバッジを追加
* macOS の最小対応バージョン表記を v14以降に統一

## 2.0.0 - 2026-06-11

### Changed

* ライセンスを GPL-2.0-or-later から GPL-3.0-or-later に更新 (破壊的変更)
    * `LICENSE` を GPL v3全文に差し替え
    * `README.md` のライセンス表記とバッジを GPL v3に更新
* iPadOS の最小対応バージョンを v15→ v17に引き上げ (破壊的変更)
