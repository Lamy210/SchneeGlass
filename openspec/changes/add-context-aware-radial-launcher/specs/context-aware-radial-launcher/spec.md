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
- **THEN** 機密候補と履歴利用を停止し、resetで履歴を消去する

#### Scenario: ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01-S05
- **WHEN** 過負荷・stale snapshot・対象権限失効が発生する
- **THEN** Partial/Unavailableまたは固定Ringへ縮退し実行時に再検証する
