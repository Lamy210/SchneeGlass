## 1. 開始条件
- [ ] 1.1 最新main/PR/ADR、依存と必要なGO、公式strict検証を確認し証跡を記録。

## 2. 実装・検証
- [ ] 2.1 全体予算と既存S01計測を照合。
- [ ] 2.2 hidden/visible、取消、memory pressure、floodを計測。
- [ ] 2.3 OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01, OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-02 の全scenarioを個別実行し、test/fixture/evidence SHAを対応付ける。

## 3. 完了条件
- [ ] 3.1 exact-head CI、必要なnative QA/owner判定、未検証・rollback/fallbackの証跡を記録。未実装要件はarchiveしない。
