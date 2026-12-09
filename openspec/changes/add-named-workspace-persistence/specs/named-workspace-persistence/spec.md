## Purpose

名前付きWorkspaceの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-NAMED-WORKSPACE-PERSISTENCE-01 Workspace保存
Workspaceは安定ID、所属、表示、配置、外観の同一世代を確定しなければならない (SHALL)。

#### Scenario: ADD-NAMED-WORKSPACE-PERSISTENCE-01-S01
- **WHEN** 有効Workspaceを保存して切り替える
- **THEN** 一致する確定世代と実際の表示を返す

#### Scenario: ADD-NAMED-WORKSPACE-PERSISTENCE-01-S02
- **WHEN** commit前にCAS競合
- **THEN** 書き込まない

#### Scenario: ADD-NAMED-WORKSPACE-PERSISTENCE-01-S03
- **WHEN** commit後OS反映が失敗
- **THEN** desiredとactualを区別しdegradedを表示

#### Scenario: ADD-NAMED-WORKSPACE-PERSISTENCE-01-S04
- **WHEN** 再起動
- **THEN** 確定世代を読み戻し安全な復旧を行う
