## 1. 開始条件
- [ ] 1.1 最新main/PR/ADR、依存と必要なGO、公式strict検証を確認し証跡を記録。

## 2. 実装・検証
- [ ] 2.1 typed catalog、scope付きsnapshot、native previewを実装。
- [ ] 2.2 approval consume/commit linearization/CAS/read-back/recoveryを検証。
- [ ] 2.3 CLI/MCP互換・取消・replay・未許可操作をnative検証。
- [ ] 2.4 ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01, ADD-SCOPED-LIVE-LAYOUT-ACTIONS-02 の全scenarioを個別実行し、test/fixture/evidence SHAを対応付ける。

## 3. 完了条件
- [ ] 3.1 exact-head CI、必要なnative QA/owner判定、未検証・rollback/fallbackの証跡を記録。未実装要件はarchiveしない。
