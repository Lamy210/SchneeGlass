## 1. 開始条件
- [ ] 1.1 最新main/PR/ADR、依存と必要なGO、公式strict検証を確認し証跡を記録。

## 2. 実装・検証
- [ ] 2.1 NUL parser、staged/unstaged/untracked/conflict/detached/unborn/invalidをfixture化。
- [ ] 2.2 snapshot identity、stale、timeoutとキャッシュを検証。
- [ ] 2.3 ADD-GIT-STATUS-OBSERVATION-01, ADD-GIT-STATUS-OBSERVATION-02 の全scenarioを個別実行し、test/fixture/evidence SHAを対応付ける。

## 3. 完了条件
- [ ] 3.1 exact-head CI、必要なnative QA/owner判定、未検証・rollback/fallbackの証跡を記録。未実装要件はarchiveしない。
