# Agent Ring

## Why
Claude Code/OpenCode等の認証済み観測sourceを既存Agent観測・Attention Inboxから表示。セッション制御や承認代行を追加しない。

## What Changes
- 優先度 P2。状態 Proposed。
- 依存: add-radial-launcher-core, add-agent-session-observation, add-agent-attention-inbox, add-privacy-mode。
- 既存安全性・配布ゲート・認可を変更しない。

## Capabilities

### New Capabilities
- `agent-radial-integration`: Agent Ring。

### Modified Capabilities
なし。

## Impact
独立したRadial UI/純粋モデルまたは評価。既存Use Caseを再利用し、未承認の権限・依存・保存writerを導入しない。
