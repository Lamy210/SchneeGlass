# Live layout操作

## Why
初期read/preview/layoutのみ。ADR-0013の30秒/32/one-shotを実際のserialized mutation gateに接続。appearance/Workspace actionは後続独立変更。

## What Changes
- Live layout操作を独立した変更として扱う。優先度 P3。
- 依存: evaluate-authenticated-local-ipc:GO, add-magnetic-layout, add-display-layout-recovery, add-privacy-mode。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `scoped-live-layout-actions`: Live layout操作。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
