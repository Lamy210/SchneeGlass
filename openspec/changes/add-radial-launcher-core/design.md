# 円形ランチャーの基本操作 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-launcher-glass, add-privacy-mode。

## Goals / Non-Goals
単一の一時overlayと共通Action Catalog。既存Launcher Glassの対象検証・handoffを再利用し、別の権限・保存経路を持たない。純粋geometry/state plannerは先行可能だが、製品統合は依存完了後。

## Decisions
NSPanel候補とSwiftUI描画を分離。global logical pointと画面visible frameを使い、カーソル近傍から安全領域にclamp。最大8 slot/リング、中心dead zone 24pt（初期案）、時計回り固定、境界tie-breakは小さいslot index。画面不足時は同じ対象のリスト。状態と確定境界は共通契約を正本とする。外部結果Unknown時は自動retryしない。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。

## 規範的追加契約
[共通契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)を状態、認可、Action Catalog、座標の正本とする。既存Catalogの実装済みを前提としない。Coreは固定単層Ringのみ。内部view/外部handoff/Workspaceを型別dispatchし、存在しないUse CaseはUnavailable。新しい許可を発行しない。

## 純粋選択状態モデル（先行実装）
RadialLauncherSelectionState は固定8 slotの単一presentation revisionと物理選択だけを保持する。開始時は未選択、重複openは拒否し、disabled/空/範囲外slotは旧選択を解除する。revision更新は同一slot集合でも選択を失効し、古いtokenは選択・再投影・closeに使えない。不正な現行projection更新はclose、旧callbackの不正更新は現行に影響しない。権威ownerによるinvalidateはprojectionを破棄し、再開には明示的な新sessionを要する。
この値はActionKey・authority generation・Privacy epoch・確定/再検証・dispatchを所有せず権限にならない。native coordinatorは単一instanceと入力順序を直列管理し、実際のPrivacy/失効/focus等の遷移でinvalidate、monitorと全表示surfaceを解放・再検証する。Geometry PlannerのslotCountを共有し、同じ物理slot集合によるhit test/選択と旧revision拒否を合成fixtureで検証する。native描画との接続・実行境界・native QA・owner GOは後続。S01/S04/S05/S07/S14の純粋fixture部分のみで、製品scenarioは全NOT RUN。
