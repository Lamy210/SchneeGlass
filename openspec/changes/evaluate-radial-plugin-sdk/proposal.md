# 拡張SDKの隔離評価

## Why
SDKの採用可否をsynthetic fixtureのみで評価。第三者コードのロード、動的実行、本番IPC、新権限、Action Chainの実装は含まない。

## What Changes
- 優先度 P3。状態 Proposed。
- 依存: add-radial-launcher-core, add-privacy-mode。
- 既存安全性・配布ゲート・認可を変更しない。

## Capabilities

### New Capabilities
- `radial-plugin-sdk`: 拡張SDKの隔離評価。

### Modified Capabilities
なし。

## Impact
独立したRadial UI/純粋モデルまたは評価。既存Use Caseを再利用し、未承認の権限・依存・保存writerを導入しない。
