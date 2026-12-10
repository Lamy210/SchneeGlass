# 操作IPC PoC

## Why
ADR-0013/#689・THREAT_MODELを参照。XPC/private socket/clipboardの比較。権限拡張なし。

## What Changes
- 操作IPC PoCを独立した変更として扱う。優先度 P1。
- 依存: 共通条件のみ。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `authenticated-local-ipc`: 操作IPC PoC。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
