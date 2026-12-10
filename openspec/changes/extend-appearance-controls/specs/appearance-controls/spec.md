## Purpose

画像・外観設定の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: EXTEND-APPEARANCE-CONTROLS-01 外観変更
外観は検証済み画像と有界設定だけを使い、draftと確定状態を分離しなければならない (SHALL)。

#### Scenario: EXTEND-APPEARANCE-CONTROLS-01-S01
- **WHEN** 画像効果を変更してCancel
- **THEN** 既存設定とassetを保つ

#### Scenario: EXTEND-APPEARANCE-CONTROLS-01-S02
- **WHEN** Saveが失敗
- **THEN** 成功表示せず旧設定を保つかunknownを示す

#### Scenario: EXTEND-APPEARANCE-CONTROLS-01-S03
- **WHEN** 古い画像処理が完了
- **THEN** 最新draftを上書きしない

#### Scenario: EXTEND-APPEARANCE-CONTROLS-01-S04
- **WHEN** Reduce Transparencyが有効
- **THEN** 可読なfallbackにする

### Requirement: EXTEND-APPEARANCE-CONTROLS-02 設定の単一所有
既存単一Glassのappearance変更は既存authority内に限定し、複数storeの一括確定を保証してはならない (SHALL NOT)。

#### Scenario: EXTEND-APPEARANCE-CONTROLS-02-S01
- **WHEN** Workspace移行未採用で一括適用を要求
- **THEN** 未対応と表示

#### Scenario: EXTEND-APPEARANCE-CONTROLS-02-S02
- **WHEN** 移行済みfieldへの旧writerが動作する
- **THEN** 拒否またはwriter無効化

#### Scenario: EXTEND-APPEARANCE-CONTROLS-02-S03
- **WHEN** 別変更が保存済み設定を更新する
- **THEN** stale draftを拒否
