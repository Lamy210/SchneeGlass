# 円形ランチャーの基本操作

## Why
単一の一時overlayと共通Action Catalog。既存Launcher Glassの対象検証・handoffを再利用し、別の権限・保存経路を持たない。純粋geometry/state plannerは先行可能だが、製品統合は依存完了後。

## What Changes
- 優先度 P1。状態 Proposed。
- 依存: add-launcher-glass, add-privacy-mode。
- 既存安全性・配布ゲート・認可を変更しない。

## Capabilities

### New Capabilities
- `radial-launcher-core`: 円形ランチャーの基本操作。

### Modified Capabilities
なし。

## Impact
独立したRadial UI/純粋モデルまたは評価。既存Use Caseを再利用し、未承認の権限・依存・保存writerを導入しない。
