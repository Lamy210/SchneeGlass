## 1. Review and preconditions
- [ ] 1.1 最新main・既存PR/ADR・OpenSpec strict validation・依存関係を確認し、owner reviewが必要な判断を未承認のまま進めない。

## 2. Implementation and verification
- [ ] 2.1 既存PRとF/U/S項目の差分表を作成し、重複実装を除外する（最新SHA・CIを記録）。
- [ ] 2.2 純粋Layoutのスナップ/整列/複数画面/lock/undoテスト。
- [ ] 2.3 Peek・折りたたみ・複数選択のnative stateと復旧、ja/en/VoiceOverを検証。
- [ ] 2.4 Appearanceの既存Fit/Fill・presetを統合後、bounded画像調整・取消/失敗テスト。
- [ ] 2.5 Snapshot横断検索・部分結果・identity保持テスト。Navigationは別ADRと安全性検証後。
- [ ] 2.6 Privacy Modeの全表示面と通知のマスク、復元テスト。
- [ ] 2.7 1/4/8/16 GlassでCPU/RSS/FD/Scope・hidden復帰を計測しS01既存gateと比較。

## 3. Integration gate
- [ ] 3.1 最新HEADのrequired CI・安全性guard・該当するnative QA・回帰計測を証跡付きで確認する。
- [ ] 3.2 GO/NO-GO・未検証・rollback手順・変更ADRを記録し、実装完了を確認後のみarchive候補にする。既存release gateは独立。
