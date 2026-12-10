# 型付き構成の移行

## Why
#690とMIGRATION_POLICYをレビュー。旧FolderSource・identity・bookmark・復旧維持。dummy source禁止。

## What Changes
- 型付き構成の移行を独立した変更として扱う。優先度 P1。
- 依存: 共通条件のみ。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `typed-glass-schema`: 型付き構成の移行。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
