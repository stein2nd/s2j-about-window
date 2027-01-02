# S2J About Window - ローカライズと翻訳指針

About 本文、License / Acknowledgements の **UI ラベル** と **本文コンテンツ** をどこまで翻訳するかの指針です。本ライブラリのボタン・シート見出しのキー一覧は [legal_text_spec.md](./legal_text_spec.md) §5.3を併せて参照してください。

## 1. 目的とスコープ `{@localization_spec:s1}`

* **目的**: macOS / iPadOS ホストが、About、License、Acknowledgements を一貫した方針でローカライズできるようにする。
* **対象**: UI ラベル (フッターボタン、push / sheet タイトル、空状態・エラー) と、ホストが渡す **About 本文**、バンドル同梱の **License / Acknowledgements ファイル**。
* **非対象**: Acknowledgements の **生成パイプライン** ([S2J Acknowledgements](https://github.com/stein2nd/s2j-acknowledgements) 等)。生成はホスト CI の責務です ([legal_text_spec.md](./legal_text_spec.md) §1.2)。

## 2. Swift Package とホストアプリの翻訳リソース `{@localization_spec:s2}`

| 層 | 誰が訳すか | 置き場所 |
| --- | --- | --- |
| License… / Acknowledgements **ボタン**、シート見出し、空状態 | **本パッケージ** (`S2JAboutWindow`) | `Bundle.module` の `en.lproj` / `ja.lproj` `Localizable.strings` |
| Acknowledgements **ボイラープレート** (`notice.*`) | **本パッケージ** + **ホスト** (任意) | モジュール `en`/`ja` を同梱。ホスト `resourceBundle` の同名キーで上書き、欠落キーはモジュールへフォールバック (`LegalTextLoader.load(…, stringsBundle:)` — [legal_text_spec.md](./legal_text_spec.md) §4.2.1) |
| About **本文** (説明・謝辞案内) | **ホストアプリケーション** | ホストの `Localizable.strings` や `L10n.tr` (例: [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) の `CozyBrewL10n`、[S2J Package Dashboard](https://github.com/stein2nd/s2j-package-dashboard) の `L10n`) |

本ライブラリは **ホスト向けの About 案内文を同梱しません**。ホストが `content` / `CozyBrewAbout.markdown` 等に **謝辞ボタン／謝辞画面の読み方** を足します (タブ UI がない macOS About では「ボタン」表現にする。英文 msgid の例は WP 側 [s2j-inquiry-destination `HelpTabs.php`](https://github.com/stein2nd/s2j-inquiry-destination/blob/main/includes/Admin/HelpTabs.php) の `aboutMarkdown()` と同内容を、ホスト `Localizable.strings` でロケール化します)。

## 3. レイヤー別の指針 `{@localization_spec:s3}`

### 3.1. UI ラベル (ボタン・画面タイトル) `{@localization_spec:s3-1}`

| 要素 | 翻訳 | 備考 |
| --- | --- | --- |
| License フッターボタン | **推奨** | macOS 慣習 **「License…」** (省略記号付き)。日本語例: **「ライセンス…」** — `About.License.Button` ([legal_text_spec.md](./legal_text_spec.md) §5.3) |
| Acknowledgements フッターボタン | **推奨** | 英語 **「Acknowledgements」** または **「謝辞」** — `About.Acknowledgements.Button` |
| シート / push 見出し (License / Acknowledgements) | **推奨** | ボタンラベルと整合 (`About.LegalText.Title.*`) |
| 空状態・ロード失敗 | **推奨** | 本パッケージ同梱の `en` / `ja` `Localizable.strings`、またはホストバンドルでオーバーライト |

本ライブラリは `Bundle.module` の `Localizable.strings` で **英語・日本語** を同梱します。ホストはバンドル内の同名キーでオーバーライト可能です ([SPEC.md](./SPEC.md) §リソース)。

**About** という語を UI に出す場合 (将来のタブ化やカスタム文言) は、ホスト判断です。**「About」** のままでも、**「概要」** でもよいです。

### 3.2. 本文コンテンツ `{@localization_spec:s3-2}`

| コンテンツ | 英文のままが一般的か | 指針 |
| --- | --- | --- |
| **License** (バンドル `LICENSE` 等) | **ほぼ必ず英文** | GPL 等の正本に近い文言。**非公式翻訳に差し替えない**。表示は `LegalTextView` プレーンテキストのまま。 |
| **Acknowledgements** (`ACKNOWLEDGEMENTS.notice.json` / `.md`) | **表、ライセンス全文、Copyright は原文** | **`{base}.notice.json`:** `NoticeMarkdownRenderer` が `notice.*` を `Bundle.module` の `Localizable.strings` (将来 String Catalog) から展開し `MarkdownView` に。**`.md` のみ:** verbatim (レガシー)。探索順は [legal_text_spec.md](./legal_text_spec.md) §4.2。 |
| **About 本文** (`content` / `AboutDefault.md`) | **どちらもあり** | ホストが書く短〜中文。**ロケール別 `AboutDefault.md` や `String(localized:)` で翻訳** するのが一般的。英語を正本にし全文英文でもよい。 |

### 3.3. 生成と表示の分離 (S2J 共通) `{@localization_spec:s3-3}`

Acknowledgements の **生成チェーン** と **About Window での表示** は分離します。翻訳指針でも、**生成ファイルをロケールごとに複製・機械翻訳しない** ことをデフォルトとします (WordPress 側の同型指針: [S2J WP Help Tab `localization_spec`](https://github.com/stein2nd/s2j-wp-help-tab/blob/main/docs/localization_spec.md))。

## 4. About への案内文 (謝辞の説明の切り出し) `{@localization_spec:s4}`

日本語の利用者向けに「謝辞タブの表は英語混在なのは意図的」と伝えたいとき、**Acknowledgements ファイルの先頭に日本語を足さない** でください (生成パイプラインの正本を汚し、次回 `ack:generate` で消えるため)。**`*.notice.json`** 利用時は案内文を **`notice.intro` 等のランタイム l10n** に任せ、About への重複説明は省略してよいです (表・ライセンス全文は依然として原文)。

**推奨**: その説明だけ **About 本文** に載せます (ホストが管理する Markdown。ロケールは `ja` 用の About 文字列／`AboutDefault.md` で分岐可)。

### 4.1. 何をどこに移すか (イメージ) `{@localization_spec:s4-1}`

macOS About (ボタン UI) 用の英文例:

```markdown
**About Acknowledgements**

The "Acknowledgements" button opens the OSS acknowledgments (`ACKNOWLEDGEMENTS.md`) generated during the build process, shown exactly as generated. The introductory English explanation and the Components table are automatically generated original text. Please use the "License…" button for the full text of the terms of use.
```

| 置かない場所 | 置く場所 |
| --- | --- |
| `ACKNOWLEDGEMENTS.md` の先頭 | About 本文の **末尾** (またはプラグイン説明の直後) |
| License 全文の前後 | (同上。License は触らない) |

**Before (望ましくない)**: `Resources/ACKNOWLEDGEMENTS.md` に手書きの日本語段落を追加 → 次回生成でオーバーライト。

**After (推奨)**: About にのみ追記。Acknowledgements は生成物のまま。

```markdown
(※ `prepend` やヘッダーでアプリケーション名・バージョンが付いたあと)

Snow Monkey Forms の管理者向けメールを、問い合わせ種別ごとの宛先に振り分けます。

---

**謝辞 (Acknowledgements) について**

「謝辞」画面の一覧はビルド時に自動生成した `ACKNOWLEDGEMENTS.md` です。サードパーティのライセンス表記・Copyright は **原文のまま** 表示しています (英語を含む行は意図的です)。法令上の表記は **License** 画面の GPL 全文を参照してください。
```

Swift ホストでは、上記を **`ja` 向け About 本文** に入れ、`en` では短い英文だけにする、といった **本文だけのロケール分岐** が典型的です。本ライブラリの API 追加は **不要** です (既存の `content` / `AboutDefault.md` で足りる)。

### 4.2. 実装検討の入口 `{@localization_spec:s4-2}`

* **ホストのみ**: About 文字列・`AboutDefault.md` の編集で完結するため、本パッケージの `docs_mod/` で API を増やす必要はありません。
* **本パッケージ**: 将来「謝辞説明の定型文をライブラリが提供する」などが必要になったときは、`docs_mod/` で案を起こし、[SPEC_STRUCTURE.md](./SPEC_STRUCTURE.md) に従って `docs/` に昇格します。

## 5. 参照 `{@localization_spec:s5}`

| 文書 | 内容 |
| --- | --- |
| [legal_text_spec.md](./legal_text_spec.md) | License / Acknowledgements 表示、ローカライズキー表 §5.3 |
| [SPEC.md](./SPEC.md) | `Localizable.strings`、`AboutDefault.md`、リソース |
| [README](../README.md) | Localization 節 (要約) |