# S2J About Window - CI/CD 仕様

## はじめに `{@spec_cicd:s-h001}`

* 本ドキュメントでは、Swift Package「S2J About Window」の CI/CD 仕様を定義します。
* 本プロジェクトの CI/CD 設計は、以下の共通 SPEC に準拠します。
    * [Swift/SwiftUI プロジェクト向け共通仕様｜CI/CD workflow](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC_CICD.md)
* 以下は、本プロジェクト固有の CI/CD 仕様をまとめたものです。
* 詳細な実装状況については、[SPEC.md](./SPEC.md) を参照。

## 1. 概要 `{@spec_cicd:s1}`

本プロジェクトでは、GitHub Actions を使用して CI/CD パイプラインを構築します。

### 1.1. 実装状況 `{@spec_cicd:s1-1}`

**実装状況**: ✅ **完全実装済み・テスト成功**: 4ワークフロー (`docs-lint` / `swift-quality` / `swift-test` / `record-ui-snapshots`) とローカルスクリプト。品質ゲートは **Docs Lint + Swift Quality + Swift Test** (§1.3)

### 1.2. 基本方針 `{@spec_cicd:s1-2}`

* Swift Package のビルド成果物 (バイナリ / XCFramework) は Git 管理対象外です。
* Universal Binary 化は SwiftPM のビルド・フェーズで自動処理されます。
* リリース用ビルドは GitHub Actions の CI ワークフローで生成し、Artifacts として管理します。
* CI/CD 環境 (GitHub Actions など) では bash が標準シェルとして使用されます。

### 1.3. ワークフロー構成 `{@spec_cicd:s1-3}`

S2J ライブラリ共通の **4ワークフロー** 構成 ([S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) / [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) のアプリケーション向けと同型。ライブラリでは `swift-quality` に **`version-check` ジョブは載せない**)。

| ファイル | ジョブ | トリガー | 役割 |
| --- | --- | --- | --- |
| `docs-lint.yml` | `lint-docs` | push / PR (Markdown 等パス) | `npm run lint:docs` |
| `swift-quality.yml` | `lint-swift` | push / PR (`main` / `develop`) | `npm run lint:swift` (SwiftLint / SwiftFormat / Periphery) |
| `swift-test.yml` | `test-macos`, `test-ios` | push / PR (`main` / `develop`) | テスト、カバレッジ、release ビルド (§1.4) |
| `record-ui-snapshots.yml` | `record-macos` | `workflow_dispatch` のみ | 参照 PNG 記録 (§1.5) |

* **Docs Lint**: `ubuntu-24.04`、`@s2j/docs-linter` (✅ 実装済み)
* **Swift Quality**: `macos-latest`、`xcodegen` / SwiftLint / SwiftFormat / Periphery を CI インストール後 `lint:swift`
* **Swift Test**: 各ジョブ `macos-26`、Xcode v26.5等を優先選択
* **Record UI Snapshots**: `macos-26`、手動のみ

### 1.4. `swift-test.yml` ジョブ構成 `{@spec_cicd:s1-4}`

**2ジョブ** (各 `macos-26`、並列実行)。組織の同時ランナー上限 (例: 2台) を超えないため、リリースビルドは独立ジョブにしません。

1. **`test-macos`**: macOS 向けユニットテスト、Codecov、続けて `swift build -c release` とビルド成果物のアップロード
2. **`test-ios`**: iOS/iPadOS 向けテスト (Xcode プロジェクト経由) と診断アーティファクト

**`swift-test` ワークフロー全体が成功** したときがテストゲートです (`test-macos` のリリースビルドは `test-ios` 完了を待たず実行される)。**静的解析** は別ワークフロー `swift-quality` (`lint-swift`) で担保します。

**`concurrency`**: 同一 ref の Swift Test は `cancel-in-progress` で直列化し、push 連打時のランナー奪い合いを抑えます。

### 1.5. `record-ui-snapshots.yml` `{@spec_cicd:s1-5}`

* **ジョブ `record-macos`**: `macos-26` 上で `AboutViewSnapshotTests` の参照 PNG を記録し、artifact **`ui-snapshot-references`** で `__Snapshots__/` を出力 (コミットは開発者が Mac 上で実施)。手順の正本は §2.6。
* **`record-ios`**: なし (参照 OS は macos-26正本、iOS は ViewInspector 等)。

## 2. ジョブ詳細仕様 `{@spec_cicd:s2}`

### 2.1. `test-macos` ジョブ `{@spec_cicd:s2-1}`

#### 2.1.1. 概要 `{@spec_cicd:s2-1-1}`

* **目的**: macOS 向けユニットテストとカバレッジに加え、SPM の release 構成ビルドをスモーク実行し、成果物をアーティファクト保存します。
* **実行環境**: `macos-26`
* **依存関係**: なし (`test-ios` と並列)

#### 2.1.2. 実行ステップ `{@spec_cicd:s2-1-2}`

1. **Checkout**
   * `actions/checkout@v5` を使用してリポジトリをチェック・アウトします。

2. **Setup Xcode**
   * `maxim-lobanov/setup-xcode@v1` を使用して Xcode をセットアップします。
   * **Xcode バージョン**: ワークフローで `26.5` 等を指定し、利用可能なアプリケーション・パスに `xcode-select` でフォールバック

3. **Run tests on macOS**
   * `swift test --enable-code-coverage` を実行して、macOS 向けのユニットテストを実行します。
   * テスト・カバレッジを有効化します。
   * `AboutViewSnapshotTests` は `CI=true` のときのみ画像比較 (`record: .never`)。ローカル `swift test` では OS 差分のため `XCTSkip` (手元比較は `FORCE_SNAPSHOT_TESTS=1`)。

4. **Upload coverage to Codecov**
   * `codecov/codecov-action@v7` を使用して、テスト・カバレッジを Codecov にアップロードします。
   * **設定**:
     * `file`: `.build/coverage/coverage.xml`
     * `flags`: `macos`
     * `name`: `macos-coverage`

5. **Build release configuration**
   * `swift build -c release` を実行します (旧 `build-release` ジョブの内容)。

6. **Upload build artifacts**
   * `actions/upload-artifact@v6` で `.build/release/` を **`s2j-about-window-build`** として保存します。

#### 2.1.3. 期待される結果 `{@spec_cicd:s2-1-3}`

* macOS 向けユニットテスト: すべて成功します。
* テスト・カバレッジ: Codecov に正常にアップロードされます。
* Release 構成: SPM が `release` でビルドし、成果物がアーティファクトに保存されます。

### 2.2. `test-ios` ジョブ `{@spec_cicd:s2-2}`

#### 2.2.1. 概要 `{@spec_cicd:s2-2-1}`

* **目的**: iOS/iPadOS プラットフォーム向けのユニットテストを実行し、テスト・カバレッジを収集します。
* **実行環境**: `macos-26`
* **タイムアウト**: `60分` (ビルド/シミュレーター起動で、時間を要する場合があるため)
* **依存関係**: なし (独立で実行可能)
* **環境変数**:
  * `LOG_DIR`: `/tmp/gha-ios-logs` (出力ログ保存先)

#### 2.2.2. 実行ステップ `{@spec_cicd:s2-2-2}`

1. **Checkout**
   * `actions/checkout@v5` を使用してリポジトリをチェック・アウトします。

2. **Xcode バージョンの選択 (フォールバック付き)**
   * 優先順位に従って、利用可能な Xcode バージョンを選択します。
   * **優先順位**: Xcode v26.1→ v26.0.1→ v16.4.0
   * **実装**: `maxim-lobanov/setup-xcode@v1` を使用し、各バージョンに対して `continue-on-error: true` を設定してフォールバックを実現します。
   * **注意**: 各セットアップ・ステップは失敗を許可し、利用可能な最初のバージョンを使用します。

3. **ログディレクトリの作成**
   * `$LOG_DIR` ディレクトリを作成します。

4. **環境検出: Xcode / SDKs / Simulators (ログ保存)**
   * Xcode バージョン、利用可能な SDK、シミュレーター・ランタイム、デバイス情報を検出し、ログに保存します。
   * **検出内容**:
     * `xcodebuild -version`
     * `/Applications` ディレクトリの内容
     * `xcodebuild -showsdks`
     * `xcrun simctl list runtimes`
     * `xcrun simctl list devices available`
   * **出力変数**:
     * `xcode_version`: 検出された Xcode バージョン
     * `has_ios_26_1`: iOS v26.1ランタイムが利用可能かどうか
     * `has_ios_26_0`: iOS v26.0ランタイムが利用可能かどうか
     * `has_ios_18_5`: iOS v18.5ランタイムが利用可能かどうか

5. **Xcode アプリケーションの強制選択 (優先順位付き)**
   * 優先順位に従って、利用可能な Xcode アプリケーションを強制選択します。
   * **優先順位**:
     1. `/Applications/Xcode_26.1.app/Contents/Developer`
     2. `/Applications/Xcode_26.1.0.app/Contents/Developer`
     3. `/Applications/Xcode.app/Contents/Developer` (26.0.1またはその他の可能性)
     4. `/Applications/Xcode_26.0.app/Contents/Developer`
     5. `/Applications/Xcode_16.4.0.app/Contents/Developer`
   * **実装**: `sudo xcode-select -s` を使用して Xcode を選択します。
   * **フォールバック**: 優先パスが見つからない場合は、`setup-xcode` の選択に依存します。

6. **Xcode とランタイムの再検出 (選択後)**
   * Xcode 選択後の状態を再検出し、ログに保存します。
   * **検出内容**:
     * `xcodebuild -version`
     * `xcodebuild -showsdks`
     * `xcrun simctl list runtimes`
     * `xcrun simctl list devices available`

7. **Swift Package の検証**
   * `swift package describe --type json` でパッケージ情報を確認します。
   * `swift package resolve` で依存関係を解決します。

8. **XcodeGen のインストール**
   * `brew install xcodegen` で XcodeGen をインストールします。

9. **Xcode プロジェクトの生成**
   * `project.yml` が存在する場合、`xcodegen generate` で Xcode プロジェクトを生成します。
   * **検証**: 生成されたスキーム・ファイル (`S2JAboutWindow-iOS.xcscheme`) の存在と内容を確認します。
   * **テストターゲット**: `S2JAboutWindowTests-iOS` は `ViewInspector` に依存し、`AboutViewSnapshotTests` / `__Snapshots__` をソースから除外。スナップショットは macOS の `swift test` のみ。
   * **ViewInspector 前提 (v3.0.7)**: `aboutSheet` は `View` エクステンションに直接 `.sheet` を付与する実装。`AboutSheetInspectorTests` (`inspect().color().sheet()` → `AboutView`) が CI で成功することを要件とする。カスタム `ViewModifier` 内の `.sheet` は検出されず `test-ios` が失敗する。

10. **シミュレーター・ランタイムとデバイスの選択 (フォールバック付き)**
    * 優先順位に従って、利用可能な iOS シミュレーター・ランタイムとデバイスを選択します。
    * **ランタイム優先順位**: iOS v26.1→ v26.0→ v18.5→ 最初に利用可能な iOS ランタイム
    * **デバイス選択**:
      * まず、選択されたランタイムに対応するデバイスを検索します。
      * 見つからない場合は、優先デバイス名 (`iPhone 17`、`iPhone 16e`、`iPhone 16`、`iPad Air`、`iPad Pro`、`iPad (A16)`) から選択します。
      * それでも見つからない場合は、最初に利用可能な iPhone または iPad を選択します。
    * **出力変数**:
      * `udid`: 選択されたデバイスの UDID
      * `name`: 選択されたデバイスの名前
      * `runtime`: 選択されたランタイム
      * `device_line`: 選択されたデバイスの行

11. **シミュレーターの起動 (ポーリング付き)**
    * 選択されたシミュレーターを起動します。
    * **実装**:
      * `xcrun simctl boot` でシミュレーターを起動します。
      * `open -a Simulator` で Simulator アプリケーションを開きます。
      * 最大60回 (約2分) ポーリングして、シミュレーターが起動するまで待機します。
    * **出力変数**:
      * `booted_udid`: 起動されたシミュレーターの UDID

12. **デバッグ: デスティネーションとビルド設定の表示**
    * `xcodebuild -showdestinations` で利用可能なデスティネーションを確認します。
    * `xcodebuild -showBuildSettings` でビルド設定を確認します。
    * ログに保存します。

13. **ランタイムバージョンの抽出と SDK の自動検出**
    * シミュレーターのランタイム・バージョンを抽出します (例: `iOS 26.0` → `26.0`)。
    * `xcodebuild -showsdks` で利用可能な iOS Simulator SDK を確認します。
    * ランタイム・バージョンと一致する SDK を自動検出します (例: `iphonesimulator26.0` for iOS v26.0)。
    * 完全一致が見つからない場合は、メジャー・バージョンで一致する SDK を検索します。
    * それでも見つからない場合は、任意の `iphonesimulator` SDK を使用します。

14. **デスティネーションの構築**
    * `xcodebuild -showdestinations` の出力から、UDID に一致するデスティネーションを検索します。
    * 見つからない場合は、デスティネーションを手動で構築します。
    * **重要**: OS バージョンを指定せず、UDID のみを使用します (`platform=iOS Simulator,id=<UDID>`)。
      * これにより、xcodebuild が自動的に適切な SDK/ランタイムをマッチングします。
      * SDK とランタイムのバージョン不一致の問題を回避します。

15. **ビルドとテスト実行 (マルチ・ストラテジー)**
    * 複数のアプローチでテストを実行します。
    * **ストラテジー A**: `xcodebuild test-without-building` (SDK 指定なし、xcodebuild が自動選択)
      * 成功した場合は終了します。
      * 失敗した場合は、ストラテジー A-2に進みます。
    * **ストラテジー A-2**: `xcodebuild test-without-building` (検出された SDK を明示的に指定)
      * 成功した場合は終了します。
      * 失敗した場合は、ストラテジー B に進みます。
    * **ストラテジー B**: `xcodebuild test` (SDK 指定なし、xcodebuild が自動選択)
      * 成功した場合は終了します。
      * 失敗した場合は、ストラテジー B-2に進みます。
    * **ストラテジー B-2**: `xcodebuild test` (検出された SDK を明示的に指定)
      * 成功した場合は終了します。
    * **共通設定**:
      * `-project s2j-about-window.xcodeproj`
      * `-scheme S2JAboutWindow-iOS`
      * `-destination`: 選択されたデバイス (UDID のみ、OS バージョンは指定しない)
      * `-enableCodeCoverage YES`
      * `-resultBundlePath`: `$LOG_DIR/result.xcresult`
    * **結果バンドルの処理**:
      * テスト実行後、結果バンドルが存在する場合、以下の情報を抽出します。
        * `xcrun xcresulttool get --path "$RESULT_BUNDLE" --format json`: JSON 形式の結果
        * `xcrun xccov view --report "$RESULT_BUNDLE"`: カバレッジ・レポート

16. **診断情報のアップロード (アーティファクト)**
    * `actions/upload-artifact@v6` を使用して、診断情報をアーティファクトとしてアップロードします。
    * **アーティファクト名**: `ios-test-diagnostics`
    * **パス**: `$LOG_DIR` (すべてのログファイルを含む)
    * **条件**: `if: ${{ always() }}` (テストが失敗しても実行)

17. **カバレッジのアップロード (Codecov) (ベスト・エフォート)**
    * `codecov/codecov-action@v7` を使用して、テスト・カバレッジを Codecov にアップロードします。
    * **設定**:
      * `file`: `.build/coverage/coverage.xml`
      * `flags`: `ios`
      * `name`: `ios-coverage`
      * `fail_ci_if_error`: `false` (失敗しても CI を継続)
    * **条件**: `if: ${{ always() }}` (テストが失敗しても実行)

#### 2.2.3. 期待される結果 `{@spec_cicd:s2-2-3}`

* iOS/iPadOS 向けユニットテスト: すべて成功します (含む `AboutSheetInspectorTests.testAboutSheetEmbedsAboutView`)。
* テスト・カバレッジ: Codecov に正常にアップロードされます (失敗しても CI は継続)。
* 診断情報: アーティファクトとして保存されます。

#### 2.2.4. 堅牢性の特徴 `{@spec_cicd:s2-2-4}`

* **Xcode バージョンのフォールバック**: 複数の Xcode バージョンを試行し、利用可能な最初のバージョンを使用します。
* **シミュレーター・ランタイムのフォールバック**: 複数の iOS ランタイムを試行し、利用可能な最初のランタイムを使用します。
* **デバイス選択のフォールバック**: 複数のデバイス名を試行し、利用可能な最初のデバイスを使用します。
* **SDK とランタイムの自動マッチング**: ランタイム・バージョンと一致する SDK を自動検出し、SDK とランタイムのバージョン不一致の問題を回避します。
* **デスティネーション構築の改善**: OS バージョンを指定せず、UDID のみを使用することで、xcodebuild が自動的に適切な SDK/ランタイムをマッチングできるようにします。
* **テスト実行のマルチ・ストラテジー**: 複数のアプローチでテストを実行し、いずれかが成功すれば CI を継続します。SDK を指定せずに実行を優先し、xcodebuild の自動選択を活用します。
* **詳細なログ記録**: すべてのステップでログを記録し、アーティファクトとして保存します。
* **診断情報の常時アップロード**: テストが失敗しても診断情報をアップロードし、問題の特定を容易にします。

### 2.3. リリースビルド (`test-macos` に統合) `{@spec_cicd:s2-3}`

旧 **`build-release`** 独立ジョブは廃止しました (3台目の `macos-26` 待ちで失敗しやすかったため)。  
リリース用 `swift build -c release` とアーティファクト `s2j-about-window-build` は **`test-macos` のステップ5–6** を参照してください (§2.1.2)。

### 2.4. `lint-docs` ジョブ (`docs-lint.yml`) `{@spec_cicd:s2-4}`

#### 2.4.1. 概要 `{@spec_cicd:s2-4-1}`

* **目的**: Markdown ドキュメントの表記揺れ、用語統一、文体チェックを実行します。
* **ワークフロー**: `.github/workflows/docs-lint.yml` (Swift Test とは別ファイル)
* **ジョブ ID**: `lint-docs`
* **実行環境**: `ubuntu-24.04`
* **依存関係**: なし (独立実行が可能)

#### 2.4.2. 実行ステップ `{@spec_cicd:s2-4-2}`

1. **Checkout** — `actions/checkout@v5` (サブモジュール不要)
2. **Setup Node.js** — `actions/setup-node@v5`、`node-version: "24"`
3. **Install dependencies** — リポジトリルートで `npm ci`
4. **Run Docs Linter** — `npm run lint:docs` (`package.json` の `lint:docs` スクリプト)

#### 2.4.3. 対象ファイル `{@spec_cicd:s2-4-3}`

`npm run lint:docs` が指定するパス (例):

* `./README.md`、`./CHANGELOG.md`
* `./docs/*.md`、`./docs/**/*.md`

#### 2.4.4. 使用する textlint 設定 `{@spec_cicd:s2-4-4}`

* **npm パッケージ**: `@s2j/docs-linter` (`package.json` / `package-lock.json`)
* **プロジェクト設定**: ルート `.textlintrc.json` (Swift プリセットを `extends`)
* **プリセット実体**: `node_modules/@s2j/docs-linter/presets/swift/.textlintrc.swift.json` など

#### 2.4.5. 期待される結果 `{@spec_cicd:s2-4-5}`

* 対象 Markdown が textlint でチェックされ、違反があるとジョブが失敗します。

#### 2.4.6. 実装状況 `{@spec_cicd:s2-4-6}`

**実装状況**: ✅ **完全実装済み・テスト成功** — `docs-lint.yml` / ルート npm 構成で運用

* 旧構成 (`tools/docs-linter` Git サブモジュール専用) は廃止。ローカルも `npm run lint:docs` で CI と同じコマンドを実行可能。

### 2.5. `lint-swift` ジョブ (`swift-quality.yml`) `{@spec_cicd:s2-5}`

#### 2.5.1. 概要 `{@spec_cicd:s2-5-1}`

* **目的**: SwiftLint / SwiftFormat / Periphery と XcodeGen 生成を含む静的解析 (`npm run lint:swift`)。
* **ワークフロー**: `.github/workflows/swift-quality.yml` (`swift-test` とは別ファイル)
* **ジョブ ID**: `lint-swift`
* **実行環境**: `macos-latest` (`setup-xcode` で `latest-stable`)
* **備考**: アプリケーション向けリポと異なり **`version-check` ジョブは載せない** (ライブラリ共通方針)

#### 2.5.2. 実行ステップ `{@spec_cicd:s2-5-2}`

1. **Checkout**: `actions/checkout@v5`
2. **Setup Xcode**: Periphery 用に IndexStore の `DYLD_LIBRARY_PATH` を設定
3. **Setup Node.js**: v24、`npm ci`
4. **Install Swift quality tools**: Homebrew (`xcodegen` / `swiftlint` / `swiftformat`) + Periphery v3.8.0
5. **`lint:swift`**: `npm run lint:swift`

#### 2.5.3. 期待される結果 `{@spec_cicd:s2-5-3}`

* 違反があるとジョブが失敗します。ローカルでも同一コマンドを推奨 (§3.9)。

#### 2.5.4. Periphery と swiftly (ローカル) `{@spec_cicd:s2-5-4}`

コンパイラの正本は **Xcode** (`xcode-select` / `xcrun`) です。`npm run lint:periphery` は [**`scripts/lint-periphery.sh`**](../scripts/lint-periphery.sh) 経由で Xcode toolchain と IndexStore を固定し、swiftly の PATH 優先に lint 成否が左右されないようにします (CI の `DYLD_LIBRARY_PATH` 設定と同型)。SPM は [`scripts/swift-deps.sh`](../scripts/swift-deps.sh) の `env -u TOOLCHAINS xcrun swift` です。

ローカルでは **ログインシェル (Cursor の `zsh -l` 含む) と対話シェルで同じ `which swift`** になるよう `.zprofile` から `.zshrc` を読み、`.zshrc` 末尾で Xcode toolchain を PATH 先頭にします (S2J Cozy Brew の `docs/dependency_updates.md` Periphery 節と同趣旨)。`~/.swiftly/env.sh` で swiftly が `swift` を先頭にすると、`.swift-version` と未インストール toolchain で **`swift -version` が失敗し Periphery が abort (終了 `133`)** することがあります。swift.org 向けは `cd ~ && swiftly use …` とします。**リポ内で `swiftly use` すると `.swift-version` を書き換える** ので注意してください。

### 2.6. `record-macos` ジョブ (`record-ui-snapshots.yml`) `{@spec_cicd:s2-6}`

#### 2.6.1. 概要 `{@spec_cicd:s2-6-1}`

* **目的**: `AboutViewSnapshotTests` の参照 PNG を **macos-26** 正本で再記録し、artifact で開発者 Mac に取り込む。
* **ワークフロー**: `.github/workflows/record-ui-snapshots.yml`
* **トリガー**: `workflow_dispatch` のみ (push / PR では走らない)
* **ジョブ ID**: `record-macos`
* **実行環境**: `macos-26` (Xcode v26.5系を優先 `xcode-select`)

#### 2.6.2. 実行ステップ `{@spec_cicd:s2-6-2}`

1. **Record**: `SNAPSHOT_TESTING_RECORD=all swift test --filter AboutViewSnapshotTests` のあと、3枚の参照 PNG の存在を `test -f` で確認 (記録モードは XCTest 終了コードを許容しないため、ファイル存在で成功判定。v3.0.7以降、旧 `update-snapshots` から移行)
2. **Upload**: `actions/upload-artifact@v6`、名前 **`ui-snapshot-references`**、パス `Tests/S2JAboutWindowTests/__Snapshots__/`

#### 2.6.3. 期待される結果 `{@spec_cicd:s2-6-3}`

* artifact をダウンロードし `__Snapshots__/` をコミット。比較は `swift-test` の `test-macos` (`CI=true`、`record: .never`)。

## 3. ローカルテスト・スクリプト `{@spec_cicd:s3}`

### 3.1. 概要 `{@spec_cicd:s3-1}`

**実装状況**: ✅ **完全実装済み** - `scripts/test-local.sh` の統合版の実装完了

* **スクリプト**: `scripts/test-local.sh`
* **目的**: コミット前に CI/CD と同じテストをローカルで実行します。
* **汎用性**: 他の Swift Package Manager プロジェクトでも使用可能
* **互換性**: CI/CD 環境 (bash) とローカル環境 (zsh) の両方で動作します。

### 3.2. 実行方法 `{@spec_cicd:s3-2}`

* **直接実行**: `./scripts/test-local.sh [オプション]` (macOS では zsh から実行可能)
* **npm スクリプトから実行**: `npm run test:local -- [オプション]`

### 3.3. 設定の優先順位 `{@spec_cicd:s3-3}`

1. コマンドライン引数
2. 自動検出 (Package.swift から)
3. 環境変数
4. デフォルト値

### 3.4. 自動的な検出機能 `{@spec_cicd:s3-4}`

* `Package.swift` からパッケージ名とライブラリ名を自動検出
* Xcode プロジェクト名の自動検出 (`.xcodeproj` ディレクトリまたは `project.yml` から)
* iOS シミュレーター・デバイスの自動検出

### 3.5. コマンドライン引数によるカスタマイズ `{@spec_cicd:s3-5}`

* `-s, --scheme-name <name>`: Xcode スキーム名
* `-d, --ios-device <device>`: iOS/iPadOS シミュレーター・デバイス名
* `-v, --ios-version <version>`: iOS/iPadOS 最小バージョン
* `--skip-ios`: iOS/iPadOS テストをスキップ
* `--enable-xcode-project`: Xcode プロジェクト生成とテストを有効化
* `--xcode-project-name <name>`: Xcode プロジェクト名
* `--xcodegen-auto-install`: `xcodegen` を自動インストール
* `-h, --help`: ヘルプを表示

### 3.6. 環境変数によるカスタマイズ `{@spec_cicd:s3-6}`

引数と自動検出が優先されます。

* `SCHEME_NAME`: Xcode スキーム名 (デフォルト: Package.swift から自動検出)
* `IOS_DEVICE`: iOS シミュレーター・デバイス名 (デフォルト: "iPad Pro")
* `IOS_VERSION`: iOS 最小バージョン (デフォルト: "18.0" — `Package.swift` の iOS v18.0とそろえる。`scripts/test-local.sh` のフォールバックも v18.0)
* `SKIP_IOS_TESTS`: iOS テストをスキップする場合は "true"
* `ENABLE_XCODE_PROJECT`: Xcode プロジェクト生成とテストを有効化 (デフォルト: `project.yml` が存在する場合に自動有効化)
* `XCODE_PROJECT_NAME`: Xcode プロジェクト名 (デフォルト: 自動検出)
* `XCODEGEN_AUTO_INSTALL`: `xcodegen` を自動インストールする場合は "true" (デフォルト: "false")

### 3.7. 実行内容 `{@spec_cicd:s3-7}`

#### 3.7.1. Swift Package テスト (macOS) `{@spec_cicd:s3-7-1}`

* `swift test --enable-code-coverage` を実行します。

#### 3.7.2. Xcode プロジェクトの生成とテスト (オプション) `{@spec_cicd:s3-7-2}`

`project.yml` が存在する場合に実行されます。

* `xcodegen generate` で Xcode プロジェクトを生成します。
* `project.yml` の `DEVELOPMENT_ASSET_PATHS` により、リポジトリ直下 `Preview Content/` が開発ビルドにのみ同梱されます (SwiftUI Canvas 用。詳細は [architecture.md](./architecture.md))。
* **コード署名**: 開発用 `.xcodeproj` は **シミュレーター/署名なし** 運用。`xcodebuild` は `CODE_SIGNING_ALLOWED=NO` を付与 (`npm run lint:build` 含む)。iOS ターゲットは `project.yml` で `CODE_SIGNING_ALLOWED: NO`。正本は [SPEC.md](./SPEC.md) §4.3。
* **プラットフォーム専用スキームの自動選択**:
  * macOS テスト実行時: `S2JAboutWindow-macOS` スキームが存在する場合は自動選択します (macOS ターゲットのみをビルド・テスト)。
  * iOS テスト実行時: `S2JAboutWindow-iOS` スキームが存在する場合は自動選択します (iOS ターゲットのみをビルド・テスト)。
  * 専用スキームが存在しない場合: 統合スキーム (`S2JAboutWindow`) を使用します。
* `xcodebuild test -project <project> -scheme <scheme> -destination 'platform=macOS'` でテストを実行します。

#### 3.7.3. iOS/iPadOS シミュレーターの確認とテスト (オプション) `{@spec_cicd:s3-7-3}`

* 利用可能なシミュレーターを確認します。
* **デバイス ID の取得**: UUID 形式 (8-4-4-4-12) で正しく抽出
* **シミュレーターの起動**: すでに起動済みの場合はスキップ、未起動の場合は自動起動します。
* iOS/iPadOS 向けビルドの確認 (`swift build -Xswiftc -sdk ... -Xswiftc -target ...`)
* Swift Package として `xcodebuild test` を試行
* Xcode プロジェクトが存在する場合は、Xcode プロジェクトとしても `xcodebuild test` を試行 (プラットフォーム専用スキームを自動選択)

#### 3.7.4. エラー・ハンドリング `{@spec_cicd:s3-7-4}`

* **詳細なエラー・メッセージとデバッグ情報の表示**: 各ステップで適切なログとエラーメッセージを出力

### 3.8. CI/CD との整合性 `{@spec_cicd:s3-8}`

* **macOS テスト**: `swift test --enable-code-coverage` を実行します (CI/CD と同じ)。
* **iOS テスト**: Xcode プロジェクトの生成、シミュレーターの起動、`xcodebuild test` の実行を実施します (CI/CD と同じ)。

### 3.9. Swift 静的解析 (`swift-quality` / ローカル) `{@spec_cicd:s3-9}`

**CI**: `swift-quality.yml` の `lint-swift` が `npm run lint:swift` を実行 (push / PR)。**ローカル** も同コマンドをコミット前に推奨 (`package.json` 経由)。

| npm スクリプト | 内容 |
| --- | --- |
| `npm run xcode:generate` | `xcodegen generate` (`Preview Content` の `DEVELOPMENT_ASSET_PATHS` を反映) |
| `npm run lint:swiftlint` | SwiftLint (`Sources` / `Tests` / `SampleApp.swift` / `Package.swift`。`PreviewContent.swift` を含む) |
| `npm run lint:swiftformat` | SwiftFormat lint |
| `npm run lint:periphery` | [`scripts/lint-periphery.sh`](../scripts/lint-periphery.sh) → `periphery scan --strict` (Xcode toolchain 固定。`retain_swift_ui_previews: true`) |
| `npm run lint:swift` | 上記を直列実行 |
| `npm run lint:build` | `SampleApp` スキームで **Debug 相当** のビルド確認 (Xcode デフォルトの DerivedData、`CODE_SIGNING_ALLOWED=NO`) |
| `npm run analyze:swift` | `SampleApp` の静的解析 (`xcodebuild analyze`) |
| `npm run build:release` | `scripts/build-release.sh` — `S2JAboutWindow-macOS` を **Release** で `build/DerivedData` に出力 |
| `npm run build:release:clean` | 上記の前に `build/DerivedData` を削除 (フル Release。SPM checkouts の掃除を含む) |
| `npm run swift:ncu` / `swift:ncu:update` / `swift:install` | SPM 依存の確認・更新・クリーン resolve (`scripts/swift-deps.sh`。§3.11) |
| `npm run swift:update` / `swift:resolve` / `swift:show-deps` | `swift package` 直たたき (補助。§3.11) |
| `npm run version:*` / `release:*` / `swift:pin-diff` | バージョン同期、リリース、マイルストーン (§3.12) |
| `swift test` | macOS: XCTest + Snapshot (`AboutViewSnapshotTests`)。参照 PNG の正本記録は **`record-ui-snapshots` / `record-macos`** (§2.6)。手元のみの更新は `__Snapshots__/` をコミット |

**iOS テスト** (`test-ios` ジョブ): `xcodegen` 後に `xcodebuild test` でテストバンドルを実行。`project.yml` の `S2JAboutWindowTests-iOS` は ViewInspector に依存し、`AboutSheetInspectorTests` を含む。スナップショット (`AboutViewSnapshotTests`) は macOS の `swift test` のみ (iOS ターゲットからソース除外)。ライブラリ側は `aboutSheet` を View 直下 `.sheet` で実装し、ViewInspector が sheet を走査できる構造を維持する (v3.0.7)。

### 3.10. ローカル Release ビルド (XcodeGen Framework) `{@spec_cicd:s3-10}`

配布の正本は SPM (`swift build -c release` → `.build/release/`、§5.1) です。XcodeGen プロジェクト向けに、ホスト・アプリケーション取り込み前や [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) の `ack:generate` と **DerivedData の置き場をそろえたい** 場合の経路です。

| 項目 | 内容 |
| --- | --- |
| スクリプト | `scripts/build-release.sh` (`npm run build:release` / `build:release:clean`) |
| スキーム | `S2JAboutWindow-macOS` |
| 構成 | `Release` |
| DerivedData | デフォルト `build/DerivedData` (環境変数 `DERIVED_DATA` でオーバーライト可。`.gitignore` の `build/` に含む) |
| 成果物 | `build/DerivedData/Build/Products/Release/S2JAboutWindow.framework` |
| 署名 | `CODE_SIGNING_ALLOWED=NO` (`lint:build` と同様) |
| 前処理 | `project.yml` があるとき `xcodegen generate` |
| 後処理 | 成功後 [`refresh-committed-xcodeproj.sh`](../scripts/refresh-committed-xcodeproj.sh) があれば実行 (§3.12.2) |

`lint:build` は **SampleApp** の手早いビルド確認、`build:release` は **Framework の Release** と **リポジトリ内 DerivedData** の組み合わせです。日常のコミット前は `lint:swift` / `test:local` を優先し、`build:release:clean` はタグ前・リリース検証向けとします。タグ前ゲートの一覧は **§3.12** を参照します。

### 3.11. SPM 依存の確認・更新 (`swift-deps.sh`) `{@spec_cicd:s3-11}`

npm の `ncu` / `npm install` に相当する SPM 用スクリプトです ([S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) の [dependency_updates.md](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) § SPM と同型)。

| npm スクリプト | `swift-deps.sh` | 内容 |
| --- | --- | --- |
| `npm run swift:ncu` | `check` | `Package.swift` の `from:` / `branch:` とリモートを比較。更新候補があれば、終了コード **1** |
| `npm run swift:ncu:update` | `update` | `from:` を最新 semver tag に上げたあとクリーン resolve (`install` 相当) |
| `npm run swift:install` | `install` | `swift package reset` → `Package.resolved` 削除 → `swift package update` |

**本リポの依存**: Textual、`swift-snapshot-testing`、ViewInspector は **`from:`** 指定。`swift:ncu:update` は tag への `from` 書き換えを試みます。

#### 3.11.1. リモート tag の解決と `from:` の書き方 `{@spec_cicd:s3-11-1}`

S2J シリーズの GitHub Release は **`vX.Y.Z` 形式の tag** が正です。`swift-deps.sh` は `git ls-remote --tags` の結果から次を行います。

| 処理 | 内容 |
| --- | --- |
| 候補の認識 | `v2.0.31` と `2.0.31` の **どちらも** semver tag として扱う (`^v?\\d+\\.\\d+\\.\\d+`) |
| 最新の選定 (`check` / `update` 共通) | **major.minor.patch** の数値でソート (タグ名に含まれる別の数字で、誤って順序が決まらない) |
| `Package.swift` への反映 (`update` のみ) | 最新 tag を `from: "X.Y.Z"` と書く。**先頭の `v` は除去** (SPM の慣例) |
| `check` の表示 | `latest tag:` はリモートの tag 名をそのまま表示 (S2J リポは多くが **`vX.Y.Z`**)。`from:` 依存は現在の `from` と比較。`branch:` 依存は main の revision に加え、参考として **常に `latest tag:` 行** を出す (`✓` / `↑` どちらでも)。出力例: [Cozy Brew dependency_updates §swift:ncu 表示例](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md#swiftncu-の表示例-branch-main) |

upstream が `v` のみ・数値のみの tag を混在させていても、`swift:ncu:update` は manifest を **v なし** の `from:` にそろえます。手順の横展開正本は [Cozy Brew dependency_updates.md § SPM](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) も参照してください。

**Xcode 同期**: `install` / `update` 後、ルートの `Package.resolved` を `{project.yml の name}.xcodeproj/.../swiftpm/Package.resolved` にコピーします (`.xcodeproj` 未生成時はスキップ。`npm run xcode:generate` 後に再実行可)。

**推奨**: 依存を上げたら `npm run swift:ncu` → 必要なら `swift:ncu:update` → `npm run test:local` / `swift build`。確定 pin は `Package.resolved` をコミットします。

**ツールチェーン**: `xcode-select` の Xcode 経由で `swift package` を実行 (`TOOLCHAINS` による swift.org 単体 toolchain は使わない)。

**`.build` ロック**: `.build` 使用中 (`lsof`) のときは **reset を試さず** `update` のみ。reset 失敗時も同様に続行 (swift の `error:` はデフォルトで抑制、`SWIFT_DEPS_VERBOSE=1` で表示)。完全クリーンは `rm -rf .build` 後に再実行。`SWIFT_DEPS_SKIP_RESET=1` で常に reset 省略。

**依存なしリポ向け (全 S2J 共通):** `Package.swift` に `.package(` がない場合 ([s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store) など)、SPM は `Package.resolved` を生成しません。`check` は終了コード **0**、`install` は完了のみ。詳細は [Cozy Brew dependency_updates § `check` / `install`](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) を参照。

**補助コマンド** (`package.json`): `swift:update` / `swift:resolve` / `swift:show-deps` は `swift package` の直たたきです。日常は **§3.11** の `swift-deps.sh` 経由を推奨します。

### 3.12. バージョン同期とリリース・マイルストーン (SPM ライブラリ) `{@spec_cicd:s3-12}`

[S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) の macOS アプリケーション向け `release:*` / `version:*` と同型です。本リポは **Acknowledgements パイプラインなし** (`ack.config.json` なし)、**`.xcodeproj` は Git 非追跡** (`*.xcodeproj` は `.gitignore`) の SPM ライブラリ向けに差分があります。

#### 3.12.1. バージョン同期 `{@spec_cicd:s3-12-1}`

| npm スクリプト | 実体 | 内容 |
| --- | --- | --- |
| `npm run version:sync` | [`sync-package-version.mjs`](../scripts/sync-package-version.mjs) | `package.json` の `version` (と任意の `buildNumber`) を `project.yml` 全ターゲットの `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` に書き込み → `xcodegen generate`。**`package-lock.json` ルート版** も追随 ([`sync-package-lock-version.mjs`](../scripts/sync-package-lock-version.mjs)) |
| `npm run version:check` | 同上 `--check` | `project.yml` / **lock ルート版** の不一致なら終了コード **1** (`release:before-tag-push` で使用) |
| `npm run version:bump-build` | 同上 `--bump-build` | 同一 semver で Xcode ビルド番号だけ +1 (本リポは通常は semver のみ) |

リリース番号の正本は **`package.json` の `version`** です。`README.md` の SPM `from:` 例と `CHANGELOG.md` も同じ番号にそろえます。

#### 3.12.2. XcodeGen の正規化と commit 候補 `{@spec_cicd:s3-12-2}`

`xcodebuild` 後に `project.pbxproj` が汚れるリポでは pbxproj を `project.yml` に戻します。本リポは **生成物をコミットしない** ため、[`refresh-committed-xcodeproj.sh`](../scripts/refresh-committed-xcodeproj.sh) は **`npm run xcode:generate` で再生成するだけ** です ([`release-commit-lib.sh`](../scripts/release-commit-lib.sh) 共通)。

| npm スクリプト | 内容 |
| --- | --- |
| `npm run release:refresh-xcodeproj` | 上記再生成を単体実行 |
| `npm run release:check-commit-paths` | [`check-release-working-tree.sh`](../scripts/check-release-working-tree.sh) `--suggest` — リリースに含めるべき追跡パスの未コミット差分と `git add` 候補を表示 |

`check-release-working-tree.sh` は差分収集の直前に、黙って [`refresh-committed-xcodeproj.sh`](../scripts/refresh-committed-xcodeproj.sh) を実行します (`--require-clean` でも同様)。[`release-commit-lib.sh`](../scripts/release-commit-lib.sh) は **S2J 共通** (正本 [Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew)) で、追跡パス一覧は `project.yml` の `name:` から組み立てます。

**タグ前の追跡パス (本リポ):** `project.yml`、`package.json`、`CHANGELOG.md`、`Package.resolved` (および `ack.config` 出力があればそのパス)。`.xcodeproj` は対象外。`Package.swift` / `package-lock.json` / `README.md` は手動で同じ commit に含める。

[`build-release.sh`](../scripts/build-release.sh) 成功後も、存在すれば `refresh-committed-xcodeproj.sh` を実行します (§3.10)。

#### 3.12.3. マイルストーン npm スクリプト `{@spec_cicd:s3-12-3}`

実体は [`release-milestones.sh`](../scripts/release-milestones.sh) です。

| npm スクリプト | マイルストーン | 主なステップ |
| --- | --- | --- |
| `npm run release:after-spm-update` | `after-spm-update` | `swift:ncu` → `xcode:generate` → `lint:build` → xcodeproj 正規化 |
| `npm run release:before-release-build` | `before-release-build` | `version:check` → `swift:ncu` |
| `npm run release:after-release-build` | `after-release-build` | (Acknowledgements スキップ) → `release:check-commit-paths` |
| `npm run release:build-distribution` | `build-distribution` | `build:release` → (Acknowledgements スキップ) → commit 候補表示 |
| `npm run release:before-tag-push` | `before-tag-push` | `version:check` → `swift:ncu` → `lint:docs` → 追跡パスがクリーンであること |

`upload-github-release` マイルストーンは **macOS .app 配布リポ専用** で、本リポの `package.json` には載せません。

#### 3.12.4. SPM pin の差分表示 `{@spec_cicd:s3-12-4}`

| npm スクリプト | 実体 | 内容 |
| --- | --- | --- |
| `npm run swift:pin-diff` | [`spm-pin-diff.sh`](../scripts/spm-pin-diff.sh) | `Package.resolved` (および `project.yml` の `name` から求めた Xcode 内コピー) の **作業ツリー vs `git diff HEAD`** を先頭〜120行表示し、Python で **identity ごとの pin 変化** (version / branch / revision) を要約。`HEAD` に `Package.resolved` がないリポでは要約のみスキップ。**§3.11.1** の tag 更新後、CHANGELOG 追記の補助 |

#### 3.12.5. 推奨フロー (タグ / GitHub Release) `{@spec_cicd:s3-12-5}`

1. **SPM 更新:** `npm run swift:ncu:update` (必要なら `npm run swift:pin-diff`)
2. **ゲート:** `npm run release:after-spm-update` → `npm run test:local`
3. **バージョン:** `package.json` の `version` を上げる → `npm run version:sync` → `CHANGELOG.md` / `README.md` の `from:` を更新
4. **コミット:** `Package.swift` / `Package.resolved` など差分を commit
5. **配布スモーク (任意):** `npm run release:before-release-build` → `npm run release:build-distribution`
6. **タグ前:** `npm run release:before-tag-push` → `git tag vX.Y.Z` → push と GitHub Release

正本の手順・横展開先は [Cozy Brew `docs/dependency_updates.md`](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) のリリース節を参照します。

## 4. テスト・カバレッジ `{@spec_cicd:s4}`

### 4.1. カバレッジ収集 `{@spec_cicd:s4-1}`

* **macOS**: `swift test --enable-code-coverage` でカバレッジを収集します。
* **iOS**: `xcodebuild test -enableCodeCoverage YES` でカバレッジを収集します。

### 4.2. カバレッジ・アップロード `{@spec_cicd:s4-2}`

* **サービス**: Codecov
* **macOS カバレッジ**: `flags: macos`、`name: macos-coverage`
* **iOS カバレッジ**: `flags: ios`、`name: ios-coverage`、`fail_ci_if_error: false`

## 5. ビルド成果物 `{@spec_cicd:s5}`

### 5.1. リリース・ビルド `{@spec_cicd:s5-1}`

* **パス**: `.build/release/`
* **形式**: Universal Binary (Swift Package Manager が自動生成)
* **アーティファクト名**: `s2j-about-window-build`

### 5.2. 診断情報 `{@spec_cicd:s5-2}`

* **パス**: `/tmp/gha-ios-logs` (iOS テスト・ジョブのみ)
* **アーティファクト名**: `ios-test-diagnostics`
* **内容**:
  * Xcode バージョン情報
  * SDK 情報
  * シミュレーター・ランタイム情報
  * デバイス情報
  * テスト実行ログ
  * 結果バンドル (`result.xcresult`)

## 6. エラー・ハンドリング `{@spec_cicd:s6}`

### 6.1. テスト失敗時の動作 `{@spec_cicd:s6-1}`

* **macOS テスト**: テストが失敗した場合、ジョブは失敗します。
* **iOS テスト**: テストが失敗した場合、診断情報がアーティファクトとして保存され、CI は失敗します。
* **カバレッジ・アップロード**: iOS テストのカバレッジ・アップロードが失敗した場合でも、CI は継続します (`fail_ci_if_error: false`)。

### 6.2. ビルド失敗時の動作 `{@spec_cicd:s6-2}`

* **リリース・ビルド**: ビルドが失敗した場合、ジョブは失敗します。

## 7. 実装状況 `{@spec_cicd:s7}`

### 7.1. 完全実装済み機能 `{@spec_cicd:s7-1}`

以下の機能は完全に実装され、テストも完了しています。

* **GitHub Actions ワークフロー** (§1.3):
  * `docs-lint.yml` / **`lint-docs`**: `npm run lint:docs` (✅)
  * `swift-quality.yml` / **`lint-swift`**: `npm run lint:swift` (✅、`version-check` なし)
  * `swift-test.yml` / **`test-macos`**、**`test-ios`**: ユニットテスト、カバレッジ、release ビルド、スナップショット比較 (✅)
    * `test-ios`: ランタイム抽出、UDID デスティネーション、診断 artifact 常時アップロード (✅)
  * `record-ui-snapshots.yml` / **`record-macos`**: 参照 PNG 記録、artifact `ui-snapshot-references` (✅、`workflow_dispatch`)
  * `concurrency`: 同一 ref の Swift Test 直列化 (`cancel-in-progress`)
* **ローカルテスト・スクリプト**:
  * `scripts/test-local.sh`: コミット前に CI/CD と同じテストをローカルで実行 (✅100% 実装完了)
  * 汎用的で、他の Swift Package Manager プロジェクトでも使用可能
  * プラットフォーム専用スキームの自動選択の機能
  * シミュレーター管理の改善 (デバイス ID の取得、起動状態の確認)
  * リリース補助: `lint-periphery.sh`、`swift-deps.sh`、`sync-package-version.mjs`、`release-milestones.sh` / `spm-pin-diff.sh` / `release-commit-lib.sh` (§3.12。Cozy Brew 横展開)

### 7.2. 実装完了率 `{@spec_cicd:s7-2}`

**CI/CD**: 100% 実装完了・テスト成功

* GitHub Actions の4ワークフローとローカルテスト・スクリプトの実装完了
* **Lint Docs** / **Swift Quality** / **Swift Test** が push、PR で品質ゲートとして動作
* **Record UI Snapshots** は手動で参照 PNG を再生成

## 8. 今後の改善予定 `{@spec_cicd:s8}`

### 8.1. 短期での改善予定 (1-3ヵ月) `{@spec_cicd:s8-1}`

* **テスト・カバレッジの向上**: 現在のテスト・カバレッジを向上させ、目標値 (70%以上) を達成します。
* **UI テストの拡張**: `NSWindow` / `LegalTextView` の Snapshot (参照画像の手順は [README.md](../README.md) の Testing 節に記載済み)。

### 8.2. 中期での改善予定 (3-6ヵ月) `{@spec_cicd:s8-2}`

* ~~**並列実行の最適化**~~: `test-macos` / `test-ios` の2ジョブ並列は実装済み (§1.4)。リリースビルドは `test-macos` に統合済み。
* **キャッシュの活用**: Swift Package の依存関係をキャッシュし、ビルド時間を短縮します。

---

## Appendix A: ワークフロー設定の詳細 `{@spec_cicd:s-appendix-a}`

### A.1. トリガー設定 `{@spec_cicd:s-a}`

```yaml
on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]
```

### A.2. 同時実行の制御 `{@spec_cicd:s-a-2}`

```yaml
concurrency:
  group: swift-test-${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

`test-macos` と `test-ios` は **依存関係なし** で並列。リリースビルドは `test-macos` 内のステップ (§2.1.2)。

### A.3. 環境変数 `{@spec_cicd:s-a-3}`

```yaml
test-ios:
  env:
    LOG_DIR: /tmp/gha-ios-logs
```

---

## Appendix B: 参考資料 `{@spec_cicd:s-appendix-b}`

* [GitHub Actions ドキュメント](https://docs.github.com/ja/actions)
* [Swift Package Manager ドキュメント](https://www.swift.org/package-manager/)
* [XcodeGen ドキュメント](https://github.com/yonaskolb/XcodeGen)
* [Codecov ドキュメント](https://docs.codecov.com/)
