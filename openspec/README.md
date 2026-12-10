# SchneeGlass OpenSpec
状態: Proposed / review revision。基準 main c6f7c940c1fbe55b2483455052b399d4e64585b2。
上位6構想は [planning/EPICS.md](planning/EPICS.md) に保持。実装可能な変更単位は changes/ の26件。既存仕様と提案を区別し、既存契約を置換しない。

- [計画・正本・ゲート](planning/README.md)
- [依存関係](planning/DEPENDENCY_MATRIX.md)
- [機能台帳](planning/FEATURE_CATALOG.md)
- [受入条件](planning/ACCEPTANCE_MATRIX.md)
- [Threat model](planning/THREAT_MODEL.md)
- [Agent event contract](planning/AGENT_EVENT_CONTRACT.md)
- [Git read-only contract](planning/GIT_READONLY_CONTRACT.md)
- [Usage data contract](planning/USAGE_DATA_CONTRACT.md)
- [SCM contract](planning/SCM_CONTRACT.md)
- [Migration policy](planning/MIGRATION_POLICY.md)
- [Capability matrix](planning/CAPABILITY_MATRIX.md)
- [Resource budget](planning/RESOURCE_BUDGET.md)
- [Implementation roadmap](planning/IMPLEMENTATION_ROADMAP.md)

CLI v2.1.1、`openspec validate --all --strict`。CIは固定digestのstandalone binaryを使用。未実行の製品検証は未完了。既存P0公開条件 #519/#547/#520/#561/#589 は変更しない。

追加: [実行契約](planning/EXECUTION_CONTRACT.md) / [機械可読依存グラフ](planning/CHANGE_GRAPH.json) / [旧要件移行](planning/REQUIREMENT_MIGRATION.md) / [再レビュー結果](planning/SECOND_REVIEW.md)。公式strict検証に加え、計画整合性guardを実行する。

[部分実装・検証証跡](planning/INTEGRATION_EVIDENCE.md) を参照。提案のmain統合を製品機能の完了やowner承認と混同しない。
