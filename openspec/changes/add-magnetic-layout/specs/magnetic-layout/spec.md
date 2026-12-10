## Purpose

吸着・整列の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-MAGNETIC-LAYOUT-01 有界配置計画
吸着と整列は決定的な計画を生成し、対象ID、lock、revision、画面境界を守らなければならない (SHALL)。

#### Scenario: ADD-MAGNETIC-LAYOUT-01-S01
- **WHEN** 同一入力で複数回計画する
- **THEN** 同一結果になる

#### Scenario: ADD-MAGNETIC-LAYOUT-01-S02
- **WHEN** lock済み対象が含まれる
- **THEN** 変更を拒否する

#### Scenario: ADD-MAGNETIC-LAYOUT-01-S03
- **WHEN** 計画後にhuman dragが発生
- **THEN** 再計画を求める

#### Scenario: ADD-MAGNETIC-LAYOUT-01-S04
- **WHEN** 有効計画を適用しUndoする
- **THEN** 元の配置を読み戻す
