# 仕様検証CI

## Why
固定CLIと全変更strict検証を導入する。CIの成功は製品実装やADR採用を意味しない。

## What Changes
- 仕様検証CIを独立した変更として扱う。優先度 P0。
- 依存: establish-openspec-baseline。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `openspec-validation-ci`: 仕様検証CI。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
