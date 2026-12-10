## 1. 開始条件
- [ ] 1.1 最新main/PR/ADR、依存と必要なGO、公式strict検証を確認し証跡を記録。

## 2. 実装・検証
- [ ] 2.1 公開リンクfallbackとAPI/host/auth/ratelimit比較。
- [ ] 2.2 read-only権限・redirect・exact head/base/merge refを検証。
- [ ] 2.3 native表示と権限取消を検証。
- [ ] 2.4 ADD-READONLY-SCM-OBSERVATION-01, ADD-READONLY-SCM-OBSERVATION-02 の全scenarioを個別実行し、test/fixture/evidence SHAを対応付ける。

## 3. 完了条件
- [ ] 3.1 exact-head CI、必要なnative QA/owner判定、未検証・rollback/fallbackの証跡を記録。未実装要件はarchiveしない。
