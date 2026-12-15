## Purpose
Context Ring・Smart Ring・検索の観測可能な契約を定義する。既存の非破壊・権限・復旧条件を維持する。

## ADDED Requirements

### Requirement: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01 プライバシーを維持した候補
システムは以下の各scenarioの結果を満たさなければならない (SHALL)。明示opt-inのローカル文脈と利用頻度による候補順序。既存Cross Glass Searchを再利用し、コマンドパレットと同一Action Catalogを共有。

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S01
- **WHEN** opt-inなしまたは文脈取得不能で起動する
- **THEN** 手動Ringを表示し、利用履歴を収集しない

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S02
- **WHEN** 許可したアプリ文脈または頻度が変化する
- **THEN** 次回表示時だけ候補順を更新し固定slotと現在の選択を変えない

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S03
- **WHEN** 登録済み対象をコマンドパレットで検索する
- **THEN** 既存認可とPrivacy projectionを通過した候補のみ表示する

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S04
- **WHEN** Privacy開始・opt-out・resetが発生する
- **THEN** Privacyは収集・利用を停止し候補を秘匿、opt-out/resetは履歴を削除し再利用しない

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S05
- **WHEN** 過負荷・stale snapshot・対象権限失効が発生する
- **THEN** Partial/Unavailableまたは固定Ringへ縮退し実行時に再検証する

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S06
- **WHEN** overlay activationでfrontmost appがSchneeGlassに変わる
- **THEN** activation前に取得したsession contextを使用し取得不能時は固定Ring

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S07
- **WHEN** Privacy中にActionを確定または履歴更新callbackが届く
- **THEN** 履歴収集・更新・利用を行わない

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S08
- **WHEN** opt-out/reset直後に旧更新callbackが届く、またはアプリが再起動する
- **THEN** 旧history epochを拒否し履歴を破棄、再起動後はoffで以前の履歴を読み込まない

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S09
- **WHEN** 30日経過・時計後退・時計前進を別fixtureで検証する
- **THEN** 期限切れを除外し時計異常時は利用停止、期限切れは復活しない

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S10
- **WHEN** Action削除・同名再登録・suggestion枠不足が発生する
- **THEN** 旧履歴を再bindせず固定slotは移動しない
