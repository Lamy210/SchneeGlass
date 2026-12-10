# Attention通知

## Why
権限判断は元client。観測された要求・質問・障害の候補だけ。

## What Changes
- Attention通知を独立した変更として扱う。優先度 P1。
- 依存: add-agent-session-observation。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `agent-attention-inbox`: Attention通知。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
