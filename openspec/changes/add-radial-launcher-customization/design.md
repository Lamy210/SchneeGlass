# スロット・階層・複数Ring設定 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-radial-launcher-core, introduce-typed-glass-schema。

## Goals / Non-Goals
明示的な登録・並べ替え・複数Ring切替。既存typed schemaの採用済みwriterを使う。dropで原本移動・コピー・実行はしない。

## Decisions
安定ID、revision、最大8 Ring、各8 slot、深さ2、全体64参照を初期案とする。対象は検証済みAction IDのみ。URLは既存LauncherのHTTPS allowlist、folderは既存scope、appは既存identity経路。設定保存は既存atomic writerとmigration/recovery、未対応schemaは読取専用。新規未知IDは拒否、既存失効参照はdisabled。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。

## 規範的追加契約
保存入力は登録時のActionKey（ID + generation）を使う。新規未知Actionは編集transaction拒否、既存dangling referenceは非実行placeholderとして維持し修復/削除を明示操作に限定。ID/表示名の再利用で再bindしない。保存結果は rejected_before_commit / committed_verified / committed_degraded / unknown。commit後の取消やdisk errorは旧構成維持と断定せず既存writerのreadback/recoveryに委譲。unknown中は編集・dispatchを停止し確定世代を再読取、再試行は新revisionの明示Save。旧writer排除と元bytes保全を継承。
Ringはroot forest（複数root可、共有DAG不可）。root深さ1、child深さ2。最大8 Ring（root含む）、各8 slot、全slot参照合計64（submenu edge含む）。Ring ID/slot IDは設定全体で一意、各childは親1個、孤立Ring・循環・missing childを拒否。slotはleaf ActionKeyかsubmenu Ring IDの排他的union、空slotは実行不可。編集はtree全体を検証しCASで原子的保存。
