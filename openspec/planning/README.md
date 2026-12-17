# 正本・ゲート
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。優先順位: AGENTS/SECURITY/採用済みADR/RELEASEの安全性契約 → 検証済みmain spec → 採用レビュー済みdelta → 提案・epic。衝突は自動解決せず、ADRとdeltaを別途レビュー。READMEは実装の証跡の入口であり全仕様を保証しない。現行mainの観測済み既存契約は specs/existing-safety-baseline に記録、追加機能はchangesのみ。既存PR #683/#684/#685/#687/#688/#689/#690/#691 は採否・最新差分を各開始時に再確認。

初期26変更にRadial Launcherの8提案を追加した。active件数は CHANGE_GRAPH.json を正とし、過去の統合・製品完了とは区別する。既存Baseline転記と専用CIは #692 でmainに統合済み。統合後の実行証跡は INTEGRATION_EVIDENCE.md を参照。これは全384項目の照合・全タスク完了・個別ADR採用ではない。依存表のGOは単なるmerge/CI successではなく、採用対象version、entitlement、環境、証跡SHA、ownerの明示決定を要する。PoCはGO/NO-GO/INCONCLUSIVEの結果と証跡・fallbackを提出すれば完了可能。NO-GO/INCONCLUSIVEでは製品変更をBlocked/Deferredにし、未完了タスクにチェックしない。未実装deltaをarchiveしてmain specへ入れない。廃止する場合は理由と代替を記録し別レビューで撤回する。Optional機能のNO-GOは既存Folderの公開条件を変更しない。

CLI: https://github.com/Fission-AI/OpenSpec/releases/tag/v2.1.1 / https://github.com/Fission-AI/OpenSpec/blob/v2.1.1/docs/cli.md 。CLI strict、依存DAG、正本/traceabilityを確認。native QAはmacOS15/26、ja/en、VoiceOver、scope、回復、S01測定。既存CIのskip/緩和禁止。owner承認が未取得の場合はPoC以降の本番権限・schema writer・network導入なし。

## 実行状態と完了の区別
[実行契約](EXECUTION_CONTRACT.md) と [CHANGE_GRAPH.json](CHANGE_GRAPH.json) を開始前に確認。GO/NO-GO/INCONCLUSIVEはPoCの結果、Proposed/Ready/In progress/Blocked/Verified/Integrated/Archived/Withdrawnは変更のライフサイクルで別物。PoCのNO-GOを実装完了または機能Capabilityとして公開しない。owner承認は対象SHA、adapter/version、OS、scope、entitlements、証拠runに紐付け、変更時失効。承認がない状態は未決。PoC完了後も不許可の本実装は未完了のまま。PoC自身のspecは実験・判定記録を表し、製品の機能を保証しない。
[レビュー再点検](SECOND_REVIEW.md) / [旧要件移行](REQUIREMENT_MIGRATION.md) / [受入条件](ACCEPTANCE_MATRIX.md)。機能台帳は全IDを網羅する計画索引であって実装の正本ではない。

[統合証跡](INTEGRATION_EVIDENCE.md) はmainへの部分実装と検証済み範囲の台帳。CIの成功は実機QAや未承認の機能のGOではない。

Radial Launcher: [共通契約](RADIAL_LAUNCHER_CONTRACT.md) / [拡張機能台帳](RADIAL_FEATURE_CATALOG.md)。旧384 IDは変更しない。

Radial拡張台帳は check_plan.py でChange/Requirement/IDの対応と欠落・重複を構造検証する。旧384 IDは独立して保持。Radialの規範は採用前の提案であり、全scenarioがNOT RUN。
