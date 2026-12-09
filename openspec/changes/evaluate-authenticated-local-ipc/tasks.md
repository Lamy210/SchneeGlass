## 1. 開始条件
- [ ] 1.1 最新main/PR/ADR、依存と必要なGO、公式strict検証を確認し証跡を記録。

## 2. 実装・検証
- [ ] 2.1 peer identity/pairing/credential/失効・再接続をADR候補化。
- [ ] 2.2 署名Sandbox macOS15/26で同一UID未pair/replay/flood/revoke/接続切断。
- [ ] 2.3 GO/NO-GOとowner判断、offline fallbackを記録。
- [ ] 2.4 EVALUATE-AUTHENTICATED-LOCAL-IPC-01, EVALUATE-AUTHENTICATED-LOCAL-IPC-02 の全scenarioを個別実行し、test/fixture/evidence SHAを対応付ける。

## 3. 完了条件
- [ ] 3.1 exact-head CI、必要なnative QA/owner判定、未検証・rollback/fallbackの証跡を記録。GO/NO-GO/INCONCLUSIVEの判定証跡とowner reviewでPoC完了可能。本実装の許可は別。実験不能scenarioは理由付きN/A、必須gateは成功扱いしない。
