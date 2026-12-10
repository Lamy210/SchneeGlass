## Purpose

Noteの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-NOTE-GLASS-01 Note保存
Noteは有界plain textを明示保存し、失敗時に旧確定内容を保たなければならない (SHALL)。

#### Scenario: ADD-NOTE-GLASS-01-S01
- **WHEN** 16KiB以内を保存
- **THEN** 再起動後も一致

#### Scenario: ADD-NOTE-GLASS-01-S02
- **WHEN** 上限超過
- **THEN** 拒否

#### Scenario: ADD-NOTE-GLASS-01-S03
- **WHEN** Cancel
- **THEN** 旧内容を維持

#### Scenario: ADD-NOTE-GLASS-01-S04
- **WHEN** 保存失敗
- **THEN** 未保存を明示しメモリdraftを保持、永続復旧を保証しない
