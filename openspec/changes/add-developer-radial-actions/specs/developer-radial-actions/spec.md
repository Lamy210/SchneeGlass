## Purpose
Developer Ringの観測可能な契約を定義する。既存の非破壊・権限・復旧条件を維持する。

## ADDED Requirements

### Requirement: ADD-DEVELOPER-RADIAL-ACTIONS-01 開発対象の安全な移動
システムは以下の各scenarioの結果を満たさなければならない (SHALL)。Git/Worktree/OpenSpec/Workspaceの既存承認済みread-only情報と明示handoffを集約。Git mutation、任意shell、AIへの自動prompt送信は対象外。

#### Scenario: ADD-DEVELOPER-RADIAL-ACTIONS-01-S01
- **WHEN** 承認済みrepoのGit状態を表示する
- **THEN** 既存read-only projectionからbranch/worktree/stale状態を表示する

#### Scenario: ADD-DEVELOPER-RADIAL-ACTIONS-01-S02
- **WHEN** Worktree・OpenSpec・登録済みTerminalを選択する
- **THEN** 既存検証済み対象を明示handoffし、shellやGit mutationを実行しない

#### Scenario: ADD-DEVELOPER-RADIAL-ACTIONS-01-S03
- **WHEN** Workspace切替を選択する
- **THEN** 既存確認とrevision検証を通じてのみ適用する

#### Scenario: ADD-DEVELOPER-RADIAL-ACTIONS-01-S04
- **WHEN** Git GO未取得・repo消失・scope失効・Privacy開始が発生する
- **THEN** 該当項目をdisabledまたは非表示とし、直接Gitを実行しない

#### Scenario: ADD-DEVELOPER-RADIAL-ACTIONS-01-S05
- **WHEN** 未承認PR操作・任意command・連鎖actionが要求される
- **THEN** 実行せず拒否する
