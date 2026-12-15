# 円形ランチャーの基本操作 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-launcher-glass, add-privacy-mode。

## Goals / Non-Goals
単一の一時overlayと共通Action Catalog。既存Launcher Glassの対象検証・handoffを再利用し、別の権限・保存経路を持たない。純粋geometry/state plannerは先行可能だが、製品統合は依存完了後。

## Decisions
NSPanel候補とSwiftUI描画を分離。global logical pointと画面visible frameを使い、カーソル近傍から安全領域にclamp。最大8 slot/リング、中心dead zone 24pt（初期案）、時計回り固定、境界tie-breakは小さいslot index。画面不足時は同じ対象のリスト。状態 idle → presented → selected → dispatching → closed、cancelはdispatch前のみ。revision/selection/sessionをnative ownerで再検証し、非同期handoffは一度だけ。外部結果Unknown時は自動retryしない。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。
