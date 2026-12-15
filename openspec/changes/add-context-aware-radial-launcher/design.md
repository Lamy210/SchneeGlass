# Context Ring・Smart Ring・検索 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-radial-launcher-customization, add-cross-glass-search, add-privacy-mode。

## Goals / Non-Goals
明示opt-inのローカル文脈と利用頻度による候補順序。既存Cross Glass Searchを再利用し、コマンドパレットと同一Action Catalogを共有。

## Decisions
公開OS APIで取得可能なfrontmost appのbundle IDのみ候補。window title、画面、clipboard、入力、他appファイルは収集しない。利用頻度はprocess内メモリのActionKey/count/lastUsedDayのみ、初期上限64、30日で期限切れ、reset/off、起動ごとoff。永続化は後続。固定slotは自動再配置しない。検索は既存authorized snapshotと上限を利用。表示中の候補は固定revision、文脈変更は次回表示に反映。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。

## 規範的追加契約
opt-in時だけ起動受付からoverlay activation前にfrontmost bundle IDを一度取得しsession/revisionへbind。self・取得不能・不整合時は固定Ring。常時追跡なし。Smart履歴はActionKey/count/lastUsedDayのみ（timestampは30日期限判定用）、最大64。初期実装ではprocess内メモリのみ、ファイル・設定・ログ・analyticsへ永続化しない。Privacy中・opt-out中は収集・更新・利用禁止。opt-out/resetはhistory epochを失効してメモリ参照を破棄、旧async callbackを拒否。再起動は常にoffで新規opt-in、旧履歴を読み込まない。永続化は削除失敗・crash・復旧の契約を独立変更で証明するまで禁止。Action削除/失効で履歴除去、同名再登録へ継承しない。UTC日単位のlastUsedDayから30日で失効、時計後退/不正時は全履歴を使用停止し明示reset、時計前進で期限切れを復活させない。固定slotを移動せず明示suggestion枠内だけに順位候補を表示し重複を除く。Privacy deny/maskはPartialより優先。
