## 1. 開始条件
- [ ] 1.1 最新main/PR/ADR、依存と必要なGO、公式strict検証を確認し証跡を記録。

## 2. 実装・検証
- [ ] 2.1 画像処理予算・preview generation・Reduce Transparencyを設計。
- [ ] 2.2 Save/Cancel・欠損asset・CAS・既存単一Glassの操作失敗を検証。一括操作はWorkspace migration採用後の別変更。
- [ ] 2.3 EXTEND-APPEARANCE-CONTROLS-01, EXTEND-APPEARANCE-CONTROLS-02 の全scenarioを個別実行し、test/fixture/evidence SHAを対応付ける。

## 3. 完了条件
- [ ] 3.1 exact-head CI、必要なnative QA/owner判定、未検証・rollback/fallbackの証跡を記録。未実装要件はarchiveしない。
