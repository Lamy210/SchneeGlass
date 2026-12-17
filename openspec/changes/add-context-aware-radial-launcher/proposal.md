# Context Ring・Smart Ring・検索

## Why
明示opt-inのローカル文脈と利用頻度による候補順序。既存Cross Glass Searchを再利用し、コマンドパレットと同一Action Catalogを共有。

## What Changes
- 優先度 P2。状態 Proposed。
- 依存: add-radial-launcher-customization, add-cross-glass-search, add-privacy-mode。
- 既存安全性・配布ゲート・認可を変更しない。

## Capabilities

### New Capabilities
- `context-aware-radial-launcher`: Context Ring・Smart Ring・検索。

### Modified Capabilities
なし。

## Impact
独立したRadial UI/純粋モデルまたは評価。既存Use Caseを再利用し、未承認の権限・依存・保存writerを導入しない。
