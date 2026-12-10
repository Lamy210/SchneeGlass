## Purpose

複数画面復元の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-DISPLAY-LAYOUT-RECOVERY-01 画面復元
既存の到達可能性復旧と保存済み配置への復元を区別しなければならない (SHALL)。

#### Scenario: ADD-DISPLAY-LAYOUT-RECOVERY-01-S01
- **WHEN** 画面が切断される
- **THEN** 既存安全な到達可能性復旧を維持

#### Scenario: ADD-DISPLAY-LAYOUT-RECOVERY-01-S02
- **WHEN** 再接続してidentityが一致する
- **THEN** 復元差分を提示

#### Scenario: ADD-DISPLAY-LAYOUT-RECOVERY-01-S03
- **WHEN** 別画面またはtopology変更
- **THEN** 無断適用しない
