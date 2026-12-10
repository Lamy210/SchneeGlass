# プライバシー表示

## Why
アプリ所有UIのみ対象。既存通知、Quick Look、外部app、OSキャプチャ保護は保証外と明示。

## What Changes
- プライバシー表示を独立した変更として扱う。優先度 P1。
- 依存: 共通条件のみ。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `privacy-mode`: プライバシー表示。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
