# Worktree

## Why
common-dirとworking tree identityを分離。個別scope、外部IDE導線のみ。

## What Changes
- Worktreeを独立した変更として扱う。優先度 P2。
- 依存: add-git-status-observation。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `worktree-observation`: Worktree。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
