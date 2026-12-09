## 1. Review and preconditions
- [ ] 1.1 最新main・既存PR/ADR・OpenSpec strict validation・依存関係を確認し、owner reviewが必要な判断を未承認のまま進めない。

## 2. Implementation and verification
- [ ] 2.1 公式Hooks/Status Lineの対応version・event/field matrix、欠落時semanticsをfixture化。
- [ ] 2.2 観測専用ingressをXPC/private local transport/user-mediated importで比較しowner review、synthetic signed PoC。
- [ ] 2.3 既存hook非干渉・認証/失効・flood/timeout・秘密投影・未許可sourceをmacOS 15/26で検証。
- [ ] 2.4 Pure event normalizer/reducer、source/sequence/dedupe/stale/session endのテスト。
- [ ] 2.5 Attention HUDと通知、privacy masking、session終了/欠落・元client導線を実装・検証。
- [ ] 2.6 Context/Usageのoptional値、account共有枠、cache/推定費用の表示と欠損テスト。
- [ ] 2.7 許可済みWorktreeへの明示紐付け、別repo/再接続・未許可rootの拒否テスト。
- [ ] 2.8 非表示・64 session/flood/再起動の計測、ja/en/VoiceOver・Claude Code実機smoke。

## 3. Integration gate
- [ ] 3.1 最新HEADのrequired CI・安全性guard・該当するnative QA・回帰計測を証跡付きで確認する。
- [ ] 3.2 GO/NO-GO・未検証・rollback手順・変更ADRを記録し、実装完了を確認後のみarchive候補にする。既存release gateは独立。
