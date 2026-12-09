## 1. Review and preconditions
- [ ] 1.1 最新main・既存PR/ADR・OpenSpec strict validation・依存関係を確認し、owner reviewが必要な判断を未承認のまま進めない。

## 2. Implementation and verification
- [ ] 2.1 #689/ADR-0013を照合しtransport比較と認証/権限ADRをowner review。
- [ ] 2.2 isolated signed PoCでmacOS 15/26 peer identity、unpaired same-user、revoke、frame/queue・disconnectの証跡を確保。
- [ ] 2.3 GO後にscope付きread-only native snapshot・Action Catalog・version schemaを実装・検証。
- [ ] 2.4 既存approval registryの30秒/32/one-shot/replay/concurrencyとnative previewを接続。
- [ ] 2.5 apply/read-back/CAS/partial rollback・human drag・topology/busy/recoveryテスト。
- [ ] 2.6 MCP stdio/CLI互換smoke、未実装action非公開、漏洩/権限負のテスト。
- [ ] 2.7 後続appearance/Workspace actionは個別PR/承認とnative QA。NO-GOならoffline/clipboardを維持。

## 3. Integration gate
- [ ] 3.1 最新HEADのrequired CI・安全性guard・該当するnative QA・回帰計測を証跡付きで確認する。
- [ ] 3.2 GO/NO-GO・未検証・rollback手順・変更ADRを記録し、実装完了を確認後のみarchive候補にする。既存release gateは独立。
