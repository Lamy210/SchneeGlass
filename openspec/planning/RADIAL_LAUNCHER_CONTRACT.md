# Schnee Radial Launcher 共通契約（提案）
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。目標はカーソル近傍の低摩擦ランチャーと開発者向け観測ビュー。参照動画の忠実な再現は未確認。既存macOS 15+ App Sandboxと非破壊契約を変更しない。

## 責務
Radial presentation → pure geometry/selection → native serialized coordinator → 既存Action Catalog/Use Case → 既存OS handoff。Action IDは表示用参照であり権限ではない。既存Launcher Glassは対象登録・identity/scope/HTTPS検証・OS handoffの正本。Radialはこれらを再実装せず、独自writer・IPC・Git/Agent接続を持たない。純粋plannerはAppKit/SwiftUI非依存。将来の単体利用を考慮しUIとUse Caseを分離するが、別配布物・別権限は今回対象外。

## 状態と優先順位
idle → presented → selected → dispatching → closed。presented/selectedで取消するとclosed。dispatching後の取消は既にOSへ渡った操作を取り消す保証ではない。session token、selection revision、対象identityを確定直前にnative ownerで検証。重複callbackは消費済みとして拒否。hover/方向移動/階層展開は選択だけ。focus喪失、sleep、画面構成変化、Privacy開始、権限失効、終了は未確定sessionをcancel。handoff結果は rejected / accepted_by_OS / failed / unknown と区別し、acceptedは起動成功や特定window focusを保証しない。unknownの自動retryは禁止。

## 初期UX
メニューバーと既存shortcut基盤を再利用、衝突時はメニューバー。中心dead zoneと画面clamp、方向キー/Enter/Escape、等価な一覧とVoiceOver、ja/en、Reduce Motion/Transparency。release確定は検証・opt-inまで無効。外部アプリのwindow管理・画面収録・入力監視・Accessibility・private APIなし。固定配置、既存Glassの操作、検索結果の表示と実行は別。

## セキュリティ・データ
既存Privacy projectionを適用し、表示/アクセシビリティ/通知/検索/ログに未認可情報を流さない。設定は既存typed storeの承認済みwriterのみ。scope/bookmark/credentialは既存管理者に委譲。登録済みapp/folder/HTTPS以外の任意command、script、Git mutation、AIへの自動送信・承認代行なし。Agent/SCM/Git観測は既存GOを継承。未承認・未実装機能はdisabled/Unavailable、静的mockは製品状態と混同しない。

## 運用・検証
予算は RESOURCE_BUDGET の初期案。既存copy/recoveryを優先、hidden時の独自pollなし。合成fixtureで角度境界/負座標/NaN/小画面/重複入力/失効競合を検証。実機でmacOS15/26・ja/en・VoiceOver・sleep/wake・複数画面・Reduce設定・shortcut衝突・100回開閉、負荷と解放を測定。失敗時は該当機能のみ無効化または一覧へ縮退。全scenario NOT RUN。既存機能の公開ゲートを緩和しない。

## 延期
Action Chainは個別操作の承認・partial/unknown outcome・補償を規範化する独立変更が必要。Plugin SDKは隔離PoCのみ。外部window制御、サムネイル、任意shell、単体配布は現時点で対象外。
