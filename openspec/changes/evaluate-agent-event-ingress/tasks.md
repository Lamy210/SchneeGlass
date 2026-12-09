## 1. 開始条件
- [ ] 1.1 最新main/PR/ADR、依存と必要なGO、公式strict検証を確認し証跡を記録。

## 2. 実装・検証
- [ ] 2.1 transport/peer/pairing/credential/失効とhook fail-openを隔離検証。
- [ ] 2.2 macOS15/26でflood/拒否/未起動/クラッシュ/既存hook出力を検証。
- [ ] 2.3 owner GO/NO-GO・対応versionを記録。
- [ ] 2.4 EVALUATE-AGENT-EVENT-INGRESS-01, EVALUATE-AGENT-EVENT-INGRESS-02 の全scenarioを個別実行し、test/fixture/evidence SHAを対応付ける。

## 3. 完了条件
- [ ] 3.1 exact-head CI、必要なnative QA/owner判定、未検証・rollback/fallbackの証跡を記録。GO/NO-GO/INCONCLUSIVEの判定証跡とowner reviewでPoC完了可能。本実装の許可は別。実験不能scenarioは理由付きN/A、必須gateは成功扱いしない。
