# Context Ring・Smart Ring・検索 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-radial-launcher-customization, add-cross-glass-search, add-privacy-mode。

## Goals / Non-Goals
明示opt-inのローカル文脈と利用頻度による候補順序。既存Cross Glass Searchを再利用し、コマンドパレットと同一Action Catalogを共有。

## Decisions
公開OS APIで取得可能なfrontmost appのbundle IDのみ候補。window title、画面、clipboard、入力、他appファイルは収集しない。利用頻度はローカルAction ID/countのみ、初期上限64、30日で期限切れ、reset/off。固定slotは自動再配置しない。検索は既存authorized snapshotと上限を利用。表示中の候補は固定revision、文脈変更は次回表示に反映。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。
