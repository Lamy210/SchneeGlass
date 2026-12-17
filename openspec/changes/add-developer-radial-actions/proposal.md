# Developer Ring

## Why
Git/Worktree/OpenSpec/Workspaceの既存承認済みread-only情報と明示handoffを集約。Git mutation、任意shell、AIへの自動prompt送信は対象外。

## What Changes
- 優先度 P2。状態 Proposed。
- 依存: add-radial-launcher-core, add-worktree-observation, add-spec-and-prompt-workflow, add-named-workspace-persistence, add-privacy-mode。
- 既存安全性・配布ゲート・認可を変更しない。

## Capabilities

### New Capabilities
- `developer-radial-actions`: Developer Ring。

### Modified Capabilities
なし。

## Impact
独立したRadial UI/純粋モデルまたは評価。既存Use Caseを再利用し、未承認の権限・依存・保存writerを導入しない。
