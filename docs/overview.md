# S2J About Window - 概要

## 存在理由・スコープ `{@overview:s-h001}`

* **名称**: S2J About Window
* **Swift Package 名**: s2j-about-window
* **元リポジトリ**: [DCOAboutWindow](https://github.com/DangerCove/DCOAboutWindow)
* **目的**: AppKit ベースの「About Window」を SwiftUI で再実装し、macOS および iPadOS アプリケーション向けの共通コンポーネントとして提供する。
* **対応 OS**: macOS v15以上、iPadOS v18以上 (3.0.0以降。Textual 利用のため)
* **主要依存**: [Textual](https://github.com/gonzalezreal/textual) 0.5.0以上 (SPM)

## 準拠仕様 `{@overview:s-h002}`

本ツールの設計は、以下の共通 SPEC に準拠します。

* [Swift/SwiftUI 共通仕様 (`SPECS.md`)](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/SPECS.md)

技術スタック・開発ルール・国際化・コーディング規約・デザイン規約・テスト方針は、上記 COMMON_SPEC に従います。  
本リポジトリでは、**プロジェクト固有の仕様**のみを `docs/` 配下の各 spec で定義します。

## 関連ドキュメント `{@overview:s-h003}`

* 仕様の入口・一覧: [specs.md](./specs.md)
* ローカライズ・翻訳指針 (`notice.*` 含む): [localization_spec.md](./localization_spec.md)
* 要件、実装状況、Backlog: [SPEC.md](./SPEC.md)
* CI/CD: [SPEC_CICD.md](./SPEC_CICD.md)
