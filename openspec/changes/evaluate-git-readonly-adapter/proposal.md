# Git副作用隔離PoC

## Why
GIT_READONLY_CONTRACTに従う。GO/NO-GOの証跡を成果物とし製品への組込みを行わない。

## What Changes
- Git副作用隔離PoCを独立した変更として扱う。優先度 P1。
- 依存: 共通条件のみ。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `git-readonly-adapter`: Git副作用隔離PoC。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
