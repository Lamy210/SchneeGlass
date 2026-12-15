# 方向選択・階層ジェスチャー

## Why
クリック/Enterを既定の確定方法とする。release-to-launchは既定無効、署名済みSandboxで起動/押下/解除の確実な対応をPoCで確認できた場合のみ採用。

## What Changes
- 優先度 P1。状態 Proposed。
- 依存: add-radial-launcher-core, add-radial-launcher-customization。
- 既存安全性・配布ゲート・認可を変更しない。

## Capabilities

### New Capabilities
- `radial-launcher-gestures`: 方向選択・階層ジェスチャー。

### Modified Capabilities
なし。

## Impact
独立したRadial UI/純粋モデルまたは評価。既存Use Caseを再利用し、未承認の権限・依存・保存writerを導入しない。
