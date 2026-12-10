# 名前付きWorkspace

## Why
MIGRATION_POLICYの単一authority案を承認後に使用。#684の表示名と別のWorkspace ID。

## What Changes
- 名前付きWorkspaceを独立した変更として扱う。優先度 P2。
- 依存: introduce-typed-glass-schema, add-display-layout-recovery, extend-appearance-controls。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `named-workspace-persistence`: 名前付きWorkspace。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
