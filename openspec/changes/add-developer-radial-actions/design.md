# Developer Ring 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-radial-launcher-core, add-worktree-observation, add-spec-and-prompt-workflow, add-named-workspace-persistence, add-privacy-mode。

## Goals / Non-Goals
Git/Worktree/OpenSpec/Workspaceの既存承認済みread-only情報と明示handoffを集約。Git mutation、任意shell、AIへの自動prompt送信は対象外。

## Decisions
既存Git adapterのowner GOを継承。登録済みrepo/worktreeのopaque IDとfreshness、既存OpenSpec view、workspace復元の既存明示確認を再利用。Terminalは登録済みappへの外部handoffのみ、command文字列・自動cd・内蔵PTYなし。SCM remote PRは既存readonly SCM採用までは登録済みHTTPS linkのみ。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。
