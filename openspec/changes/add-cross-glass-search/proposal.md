# 横断検索・閲覧

## Why
許可済み直下Snapshotのみ。階層移動はroot/identity/copy先変更の別ADR後に限定的な後続変更。

## What Changes
- 横断検索・閲覧を独立した変更として扱う。優先度 P1。
- 依存: 共通条件のみ。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `cross-glass-search`: 横断検索・閲覧。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
