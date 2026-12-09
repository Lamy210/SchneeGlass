# 仕様正本・既存契約

## Why
実装済みの非破壊Folder・既存保存/復旧・offline planの証跡を基準化する。未実装をmain specに入れない。

## What Changes
- 仕様正本・既存契約を独立した変更として扱う。優先度 P0。
- 依存: 共通条件のみ。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `openspec-baseline`: 仕様正本・既存契約。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
