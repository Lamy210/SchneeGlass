## 1. Review and preconditions
- [ ] 1.1 最新main・既存PR/ADR・OpenSpec strict validation・依存関係を確認し、owner reviewが必要な判断を未承認のまま進めない。

## 2. Implementation and verification
- [ ] 2.1 既存Developer Glass/marker・Git/Agent/typed仕様と重複排除、各mode capability matrixを作成。
- [ ] 2.2 Spec/Prompt/Taskのbounded plain text、preview/copy/cancel、秘密非出力・source identityテスト。
- [ ] 2.3 read-only GitHub API/外部リンクの比較、通信権限・Keychain・host制限ADRをowner review。
- [ ] 2.4 承認後のみSCM adapter、auth/redirect/429/403/stale/exact-head fixtureを実装。
- [ ] 2.5 Team metadataの公式adapter対応表、Unknown/重複警告のテスト。
- [ ] 2.6 Developer workspaceのnative integration・アクセス制御・ja/en・VoiceOver・外部handoff失敗テスト。

## 3. Integration gate
- [ ] 3.1 最新HEADのrequired CI・安全性guard・該当するnative QA・回帰計測を証跡付きで確認する。
- [ ] 3.2 GO/NO-GO・未検証・rollback手順・変更ADRを記録し、実装完了を確認後のみarchive候補にする。既存release gateは独立。
