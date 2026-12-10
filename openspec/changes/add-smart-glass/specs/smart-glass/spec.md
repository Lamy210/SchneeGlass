## Purpose

Smart Glassの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-SMART-GLASS-01 動的表示
Smart Glassは許可済みSnapshotを非破壊で評価し結果の完全性を明示しなければならない (SHALL)。

#### Scenario: ADD-SMART-GLASS-01-S01
- **WHEN** 有効条件に一致
- **THEN** 一致参照だけ表示

#### Scenario: ADD-SMART-GLASS-01-S02
- **WHEN** 不正ASTまたは上限超過
- **THEN** 拒否

#### Scenario: ADD-SMART-GLASS-01-S03
- **WHEN** 欠損メタデータ
- **THEN** Unknownを区別

#### Scenario: ADD-SMART-GLASS-01-S04
- **WHEN** truncated Snapshot
- **THEN** 部分結果を明示
