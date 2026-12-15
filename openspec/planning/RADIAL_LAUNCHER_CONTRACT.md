# Schnee Radial Launcher 共通規範契約（採用前の提案）
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。以下は採用後の実装が満たす規範であり、製品機能の採用・実装・実機QA・owner GOを宣言しない。既存AGENTS/SECURITY/採用ADR/配布条件が優先。参照動画の忠実な再現は未確認。

## 責務・型付きAction Catalog
Presentation → pure geometry/selection → native serialized coordinator → 型付きAction Catalog/既存Use Case → OS adapter。Catalogは新規統合境界であり現行mainに実装済みと仮定しない。Launcher Glassは外部対象の登録/identity/scope/HTTPS検証とhandoffの正本。Radial、Command Palette、Launcher Glassは同じ解決と実行境界を再利用する。独自writer・IPC・Git/Agent接続を作らない。
ActionKey = (opaque stable ID, registration generation)。登録は既存の明示操作と承認済みstoreのみ。ID再利用/同名対象への暗黙再bind禁止。resolveは現在のidentity、scope、capability、privacy epoch、freshnessを検証し、display projectionは認可済みフィールドだけ。ActionKeyは権限ではない。Action種別は externalHandoff(app/folder/HTTPS)、internalView(既存の認可済み表示)、workspaceSwitch(既存の明示確認と適用)。未実装・未採用はUnavailable。外部イベントや任意文字列からActionを自動登録しない。Catalogは直接shell、Git mutation、AI承認、原本変更、新規外部権限を提供しない。
結果型: 共通 rejected（開始前）/unknown（開始可否または結果不明）。externalHandoffは accepted_by_OS / failed、internalViewは presented / failed、workspaceSwitchは既存commit/recovery結果をそのまま返す。OS受理は起動成功や特定window focusの証明ではない。unknownを成功・失敗へ自動変換しない。

## 状態・線形化
状態は idle → presented ↔ selected → revalidating → dispatching → closed、または precommit cancel/reject → closed。単一overlay/session。session tokenは再利用しない。選択はActionKey、slot/geometry/context/config revision、privacy epochとauthority generationをbind。非同期解決から戻るたび再検証。最終再検証・失効・one-shot消費・既存Use Caseへの開始を同一serialized native ownerで順序付ける。開始直前の検証から開始までawait/actor reentrancyを挟まない。OS側の外部変化を完全に原子化できると主張せず既存adapterのidentity/scope検証を維持。開始前に処理された取消/失効/Privacyはdispatch 0。開始後は新規操作を拒否し既存操作の取消を保証しない。内部Workspace確認は別の既存commit境界まで独自の権限を与えず失効を再検証。非同期完了は元tokenの結果だけを更新し別sessionを開かない。timeout/応答喪失はunknown、自動retry禁止。復旧/再試行は新sessionと明示操作。focus喪失、sleep、lock、画面構成変更、Privacy開始、登録解除、終了で未確定tokenを失効しmonitorを解放。

## 入力・階層・Geometry
既存visibility shortcutはKeyUpで動く。別shortcut名/handler/controllerを使用し既存動作を変えない。通常起動eventは確定eventとして使用禁止。クリック/Enter既定、releaseはGesturesの隔離PoC・owner GO・opt-inまで無効。hover/方向移動/submenuは選択のみ。Coreは固定単層、Customizationが編集可能treeを所有しGesturesは依存完了後に階層対応。
macOS adapterがAppKit screen logical pointsに統一し、原点/向き/backingScaleの変換を描画と入力で共有。pure plannerは有限値かつ正面積のvisible frameのみ受理。選択原点はclamp後の描画中心。半径は1pt以上のinnerとそれより大きいouter、座標・寸法・frame両端・半径の絶対値は1,000,000pt以下（数値安全上限、実ディスプレイの仕様ではない）。inner未満とouter超過は未選択、inner境界を含みouter境界を含む。角度は画面上の北を0、時計回りに正、[0,360)へ正規化、slot中心間隔45度（固定8位置）、境界は小さいindex（数学的境界の浮動小数点誤差補正は1e-9度以内）、空/disabled slotは選択不能。hysteresisは採用前に実測で固定し初期案3度、dead zoneと外周の拒否を上書きしない。NaN/無限大/不正frameは拒否、収まらなければ等価なlist。mixed DPI/負座標/画面切替を検証。描画・hit-test・アクセシビリティは同じgeometry revision、外観変更中は未確定選択を失効。方向キー/Enter/Escape、VoiceOver、ja/en、Reduce Motion/Transparency、メニューバーfallbackを提供。

## Privacyとauthority
既存Privacy projectionが正本。deny/maskはstale/Partial/disabledより優先。Ring/list/search/AX/通知/件数/アイコン/キャッシュ/診断に秘匿対象を露出しない。機密候補は表示せず、残存disabled表示は非機密の一般placeholderのみ。Privacy開始で未確定tokenと旧projection/async resultを失効、表示の除去を同一ownerで順序付け、Privacy解除は現在の認可で再投影。初期RadialはPrivacy中に機密Actionをdispatchしない。Context履歴収集/更新/利用を停止。初期Smart履歴はprocess内メモリだけ、終了・opt-out/resetで破棄し、起動ごとに既定off。永続化はcrash-safeな削除/復旧とPrivacyを独立に評価する後続変更とする。既送信情報や外部OSへ渡った操作の回収は保証しない。Git/Agentは既存owner GOの対象version/環境/権限を継承し未承認はUnsupported。観測は実行権限でない。

## 運用・検証
予算は RESOURCE_BUDGET の初期案。既存copy/recovery優先、hidden時に独自pollなし。受入表の各scenarioに個別evidenceを要求し、複数条件を含む場合は全分岐の独立fixture/expected/actualをreferenceに紐付ける。一分岐でも未実施なら全体PASSにしない。macOS15/26、ja/en、VoiceOver、sleep/wake、複数画面、Reduce設定、shortcut衝突、100回開閉、負荷/解放を実測。未検証はNOT RUN。失敗時は該当機能のみ無効化/一覧へ縮退。既存配布ゲートを緩和しない。

## 延期
Action Chainは別OpenSpecで個別承認、partial/unknown、補償を設計。Plugin SDKは宣言型descriptorの隔離評価のみで外部processの認証/隔離を証明しない。外部window制御、画面収録、入力監視、Accessibility権限、任意shell、単体配布は対象外。
