# Launcher

## Why
明示選択のapp/folder/https linkのみ。外部handoff、任意shell/スクリプトなし。

## What Changes
- Launcherを独立した変更として扱う。優先度 P2。
- 依存: introduce-typed-glass-schema。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `launcher-glass`: Launcher。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
