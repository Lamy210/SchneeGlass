# スロット・階層・複数Ring設定

## Why
明示的な登録・並べ替え・複数Ring切替。既存typed schemaの採用済みwriterを使う。dropで原本移動・コピー・実行はしない。

## What Changes
- 優先度 P1。状態 Proposed。
- 依存: add-radial-launcher-core, introduce-typed-glass-schema。
- 既存安全性・配布ゲート・認可を変更しない。

## Capabilities

### New Capabilities
- `radial-launcher-customization`: スロット・階層・複数Ring設定。

### Modified Capabilities
なし。

## Impact
独立したRadial UI/純粋モデルまたは評価。既存Use Caseを再利用し、未承認の権限・依存・保存writerを導入しない。
