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

### Requirement: ADD-NAMED-WORKSPACE-PERSISTENCE-02 確定状態と観測状態
Workspaceは単一確定generationとOS反映を区別し、両方の一致前に成功表示してはならない (SHALL NOT)。

#### Scenario: ADD-NAMED-WORKSPACE-PERSISTENCE-02-S01
- **WHEN** 保存後に画面配置が部分反映
- **THEN** committed_degradedを示す

#### Scenario: ADD-NAMED-WORKSPACE-PERSISTENCE-02-S02
- **WHEN** commit結果が不明
- **THEN** unknownで無断retryしない

#### Scenario: ADD-NAMED-WORKSPACE-PERSISTENCE-02-S03
- **WHEN** lock/busy/topology変更がcommit前に発生
- **THEN** 拒否し現世代維持

#### Scenario: ADD-NAMED-WORKSPACE-PERSISTENCE-02-S04
- **WHEN** Undo後に別の設定更新がある
- **THEN** stale compensationを拒否
