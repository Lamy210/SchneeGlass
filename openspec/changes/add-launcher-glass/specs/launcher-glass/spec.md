## Purpose

Launcherの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-LAUNCHER-GLASS-01 明示handoff
Launcherは検証済み対象と明示ユーザー操作を要求しなければならない (SHALL)。

#### Scenario: ADD-LAUNCHER-GLASS-01-S01
- **WHEN** 登録済みappを選択
- **THEN** 公開OS APIでhandoff

#### Scenario: ADD-LAUNCHER-GLASS-01-S02
- **WHEN** 対象が消失
- **THEN** 拒否

#### Scenario: ADD-LAUNCHER-GLASS-01-S03
- **WHEN** 未許可schemeやcommandを入力
- **THEN** 実行せず拒否
