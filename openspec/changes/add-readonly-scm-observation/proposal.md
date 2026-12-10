# PR・CI観測

## Why
SCM_CONTRACTに従う。ネットワーク・Keychain ADRとowner承認が開始条件。

## What Changes
- PR・CI観測を独立した変更として扱う。優先度 P3。
- 依存: add-git-status-observation。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `readonly-scm-observation`: PR・CI観測。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
