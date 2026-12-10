# Session状態

## Why
AGENT_EVENT_CONTRACT準拠。取得可能性と観測時刻を明示、Worktree連携は任意。

## What Changes
- Session状態を独立した変更として扱う。優先度 P1。
- 依存: evaluate-agent-event-ingress:GO。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `agent-session-observation`: Session状態。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
