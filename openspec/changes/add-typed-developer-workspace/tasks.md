## 1. Review and preconditions
- [ ] 1.1 最新main・既存PR/ADR・OpenSpec strict validation・依存関係を確認し、owner reviewが必要な判断を未承認のまま進めない。

## 2. Implementation and verification
- [ ] 2.1 #690/#691と既存Folder構成を照合し、型・保存先・上限・downgradeのADRを所有者レビュー。
- [ ] 2.2 旧/新fixture、未知kind、破損、migration冪等性、CAS、backup/restoreを隔離テスト。
- [ ] 2.3 Shelfの純粋モデルと既存root/action再検証を接続、原本不変を検査。
- [ ] 2.4 Note editor・owned store・Save/Cancel/失敗・16KiB境界と復元のテスト。
- [ ] 2.5 Smart条件AST、上限、部分結果と再評価、Launcher明示handoffのテスト。
- [ ] 2.6 Workspace保存/差分/切替/undo、display切断・busy/recovery・revision競合のテスト。
- [ ] 2.7 macOS 15/26 native QA、ja/en/VoiceOver、hidden時Scope/Watcherと性能の検証。

## 3. Integration gate
- [ ] 3.1 最新HEADのrequired CI・安全性guard・該当するnative QA・回帰計測を証跡付きで確認する。
- [ ] 3.2 GO/NO-GO・未検証・rollback手順・変更ADRを記録し、実装完了を確認後のみarchive候補にする。既存release gateは独立。
