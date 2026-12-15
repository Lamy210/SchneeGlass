# 方向選択・階層ジェスチャー 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-radial-launcher-core。

## Goals / Non-Goals
クリック/Enterを既定の確定方法とする。release-to-launchは既定無効、署名済みSandboxで起動/押下/解除の確実な対応をPoCで確認できた場合のみ採用。

## Decisions
押下sessionを一つだけ保持し、dead zone、境界hysteresis、submenuへの移動は選択にとどめる。releaseは同一sessionの有効なleafが明示的に選択された場合のみ。ショートカット衝突・key repeat・イベント欠損・focus変化はcancel。グローバルkeylogger、入力監視権限、Accessibility、イベント注入は禁止。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。
