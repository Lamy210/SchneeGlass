# 画像・外観設定

## Why
#683/#687と重複を除く。画像自体のblur/明暗・角丸・枠線、個別設定を先行。継承・一括適用はWorkspace migration採用後の別変更、MIGRATION_POLICY準拠。任意背景blurは非保証。

## What Changes
- 画像・外観設定を独立した変更として扱う。優先度 P1。
- 依存: 共通条件のみ。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `appearance-controls`: 画像・外観設定。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
