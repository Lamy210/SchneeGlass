## Purpose

プライバシー表示の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-PRIVACY-MODE-01 表示秘匿
Privacy Mode中は対象Glassの名前、内容、アイコン、プレビューと新規通知を秘匿しなければならない (SHALL)。

#### Scenario: ADD-PRIVACY-MODE-01-S01
- **WHEN** 有効化後にSnapshot更新
- **THEN** 新項目もmask

#### Scenario: ADD-PRIVACY-MODE-01-S02
- **WHEN** VoiceOverで対象へ移動
- **THEN** 非公開内容を読まない

#### Scenario: ADD-PRIVACY-MODE-01-S03
- **WHEN** 既送信通知や外部Quick Lookがある
- **THEN** 保証外を明示し可能な自アプリ表示のみ閉じる

#### Scenario: ADD-PRIVACY-MODE-01-S04
- **WHEN** 明示解除
- **THEN** 現在の許可状態で再描画

### Requirement: ADD-PRIVACY-MODE-02 外部投影
Privacy Modeはアプリ内の所有表示面と初期live/exportの新規外部投影を制限しなければならない (SHALL)。

#### Scenario: ADD-PRIVACY-MODE-02-S01
- **WHEN** 有効化時に未消費live approvalがある
- **THEN** 失効

#### Scenario: ADD-PRIVACY-MODE-02-S02
- **WHEN** 有効化中に新規snapshot/export要求
- **THEN** 拒否

#### Scenario: ADD-PRIVACY-MODE-02-S03
- **WHEN** 既に外部へ出た情報がある
- **THEN** 回収保証なしと明示
