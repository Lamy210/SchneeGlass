# Context・Usage

## Why
USAGE_DATA_CONTRACTとRESOURCE_BUDGETに従う。実課金と推定の分離。Compact履歴はメタデータのみ。

## What Changes
- Context・Usageを独立した変更として扱う。優先度 P2。
- 依存: add-agent-session-observation。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `agent-context-and-usage`: Context・Usage。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
