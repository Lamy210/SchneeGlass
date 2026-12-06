# U04 日英ローカライズの棚卸しと退行防止

Issue #561。対象基準: main `b71c41846be95f6836fdef8937bfb2cc876ec370`。既存のPresentation resource bundleを利用し、権限・設定schema・ファイル操作契約を変えない。

## 今回確認した範囲

| 分類 | 確認した実装 | 結果 |
| --- | --- | --- |
| 状態・復旧・検索・コピー | SchneeGlassWorkspaceView / SchneeGlassDesktopGlassView / WorkspaceNotification / PendingCopyRecoveryCenterModel | 主要な画面文言は既存キー。実機の表示と翻訳品質は未確認 |
| メニュー・設定・起動時の通知 | SchneeGlassApp / DesktopGlassPanelCoordinator / GlassMenuLabels | 主要文言は既存bridge。ブランド・数字・ショートカット等の固定表記は下記 |
| フォルダ選択 | CompositionRoot / NativeFolderSelector / NativeFolderReconnectSelector | 実アプリはadd/reconnect/recoveryの翻訳済みpromptとmessageを注入。adapterの英語defaultは直接初期化時の互換契約 |
| アクセシビリティ・メタデータ | GlassInteractiveFileTile / GlassListItemMetadata / DesignSystem | 呼出元で解決した文言を利用。VoiceOver実機読み上げは未確認 |
| リソース | en/ja GlassStatus.strings | 各330キー、同一キー集合。日英の値が完全一致するキーは0件。日本語文字を含まない値は `menuGlasses = Glass` のみ |

上記は主要経路とリソースの静的棚卸しであり、全UI状態を網羅した監査ではない。動的文字列、AppKit標準ダイアログ、実際の翻訳文脈、キーボード・VoiceOverは実機で確認する。

## 意図的な固定表記

- `menuGlasses` の日本語値 `Glass` は製品内の対象名称として維持する。例外はkeyと完全一致する値の組で管理し、他キーや別の英語値を許容しない。
- SchneeGlassの製品名、ユーザーが付けたGlass名・ファイル名、SF Symbols名、キーボードショートカット、数値のopacity表示は翻訳対象の英語文章ではない。
- 起動失敗alertの `OK` は現行の共通表記。実機QAで適切か確認する。
- NativeFolderSelector等のdefault英語文言は現行CompositionRootの表示経路では使用されない。adapterにPresentationへの依存を追加しない。

## 退行検出

既存 `verify-localization-bundle.py` のsource/packaged一致と書式検証に、日本語文言のcoverage guardを追加する。空白のみの文言、日英同一（外側の空白差を含む）、日本語文字を一切含まない日本語文言は、上記の明示例外を除き拒否する。文字種の検査はヒューリスティックであり、翻訳の意味・品質を保証しない。新しい意図的な例外は理由とkey/valueを同一PRでレビューする。

fixtureはsourceとbundleの両方を同一英語にした場合にも拒否されることを確認する。既存のformat guard、resource bundle検証、File Safety/Architectureは維持する。

## 未完了の実機QA

macOS 15/26の同一候補ZIPを日英それぞれの環境で展開・起動し、狭いwindow・light/dark・復旧/コピー状態・VoiceOver・件数/数値/折返し・ファイル名非翻訳を確認する。未確認ケースをPASSにしない。[Manual QA](MANUAL_QA.md) と [v1.0 roadmap](V1.0_RELEASE_ROADMAP.md) に従う。#561は実機証跡が揃うまでopen維持。

## 日本語最小サイズの描画smoke（基準画像比較ではない）

Canonical CIは別suite `LocalizedMinimumSizeRenderTests` を明示実行し、`ja_JP` / light・darkで次の合成状態を描画する。

| 状態 | 固定論理サイズ（pt） |
| --- | --- |
| Workspace 設定復旧が必要 | 520 × 420 |
| Workspace 外部volume unavailable・長い日本語タイトル | 520 × 420 |
| Desktop Glass 外部volume unavailable・再接続 | 240 × 160 |
| Desktop Glass enumeration failed・再試行 | 240 × 160 |
| Desktop Glass 空folder | 240 × 160 |
| Desktop Glass 再接続不可（volume unavailable） | 240 × 160 |
| Desktop Glass 単一コピー中・長い日本語filenameと% | 240 × 160 |
| Desktop Glass 複数コピー中・進捗件数 | 240 × 160 |

既存の英語19基準画像・契約・比較精度を変更しない。新suiteはNSHostingView/AppKitによるPNG生成を検証し、16個の固定名の出力とPNGヘッダー・最小pixel寸法をCIで確認する。既存ファイルへの上書きを認めない。通常のpackage testsでは出力環境変数を与えない。Canonicalの専用stepで新規一時ディレクトリを指定し、未実行や出力不足は失敗する。

合成状態のみを使用し、実ユーザーのファイル、path、bookmark、設定を読み取らない。CI artifact `SchneeGlass-ja-minimum-size-review-<run>-<attempt>` を14日保持し、人が実際に画像を確認する。文字切れ、折返し、ボタンの到達性、配色、空白画像や描画欠落を確認し、結果を#561へ記録する。PNG生成・サイズ検証だけでは翻訳品質、非blank、clipping不在、操作性、VoiceOver、実画面描画を証明しない。確認前に新しい日本語baselineをcommitしない。#650の可変レイアウトを対象に、単一/複数copyingではキャンセル表示、原本非変更の説明、長いfilename/進捗件数を確認する。再接続不可ではinline再接続ボタンが出ないこと、空folderでは不要な操作が出ないことを確認する。copyingは合成状態の描画だけであり、実際のコピー・キャンセル・権限遷移を起こさない。

macOS 15/26での配布物実機QAは引き続き必須。ここでの最小サイズは現行WorkspaceSurfaceとGlassPlacementの制約であり、ウィンドウchromeや実機での操作可能範囲を保証しない。

### 2026-12-06 CI画像のレビューと修正

Run 47671963778 / artifact 15999220547 の合成16枚（Light/Dark）を画像として確認。空・再接続不可・Workspace復旧・利用不可の状態表示と、キャンセル／更新／再接続ボタンの表示を確認。最小サイズで単一コピーの長いファイル名がスクロール領域を占有し、進捗文末・原本非変更説明が初期viewportに収まらない。失敗／再接続可能時の長文説明も初期viewportに収まらないが、既存の設計は説明のスクロールと固定アクションであり、静止PNGだけでは末尾の到達性を検証できない。単一コピーに限り、自然サイズの全文が収まらないときは短いコピー中の表示・原本非変更説明・固定キャンセルを優先し、全文はhelp/Accessibility labelに保持する候補を追加。極小時は従来のスクロールに戻る。再生成画像で文字・配色・アクションを確認し、実機でスクロール・help・VoiceOver・キャンセルを検証する。目視レビュー完了や実機QA合格としては扱わない。
