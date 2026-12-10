# Git状態・badge

## Why
承認済みadapterの固定操作だけ。GIT_READONLY_CONTRACT準拠。

## What Changes
- Git状態・badgeを独立した変更として扱う。優先度 P1。
- 依存: evaluate-git-readonly-adapter:GO。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `git-status-observation`: Git状態・badge。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
