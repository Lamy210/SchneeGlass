# Radial外観Studio 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-radial-launcher-customization, extend-appearance-controls。

## Goals / Non-Goals
既存外観編集契約を再利用し、透過率、色、アイコンサイズ、形状、アニメーションを選択。テーマ共有・任意画像・plugin描画なし。

## Decisions
macOS 26 Liquid Glassは利用可能性確認後の候補、macOS 15は既存material/NSVisualEffectView候補。rendering adapterを分離し操作・hit test geometryは外観から独立。既存preview/Save/Cancelと同じrevision契約。Reduce Transparency/Motion、高contrast、文字拡大はOS設定を優先。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。
