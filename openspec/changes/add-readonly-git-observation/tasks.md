## 1. Review and preconditions
- [ ] 1.1 最新main・既存PR/ADR・OpenSpec strict validation・依存関係を確認し、owner reviewが必要な判断を未承認のまま進めない。

## 2. Implementation and verification
- [ ] 2.1 Git CLI/libgit2/外部handoffの比較、version/license/依存、Sandbox適合と副作用のADRを作成しowner review。
- [ ] 2.2 隔離fixtureでmacOS 15/26 signed sandbox、malicious config・scope逸脱・read-only・network・child cleanupを検証しGO/NO-GOを記録。
- [ ] 2.3 GOの場合のみ固定adapter・NUL parser・branch/HEAD/status fixture・bounded executionを実装。
- [ ] 2.4 Worktree identity/許可外metadata/locked/prunable/欠損をテスト。
- [ ] 2.5 Folder badge・変更filter・repo/worktree一覧、stale更新と手動handoffを検証。
- [ ] 2.6 1/4/16 repoの計測、非表示停止、timeout/取消、ログ秘匿・native QA。

## 3. Integration gate
- [ ] 3.1 最新HEADのrequired CI・安全性guard・該当するnative QA・回帰計測を証跡付きで確認する。
- [ ] 3.2 GO/NO-GO・未検証・rollback手順・変更ADRを記録し、実装完了を確認後のみarchive候補にする。既存release gateは独立。
