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
- **THEN** 未承認・失効はUnavailable、Privacyはdeny/maskを優先し機密名・件数を表示せず、直接Gitを実行しない

#### Scenario: ADD-DEVELOPER-RADIAL-ACTIONS-01-S05
- **WHEN** 未承認PR操作・任意command・連鎖actionが要求される
- **THEN** 実行せず拒否する

#### Scenario: ADD-DEVELOPER-RADIAL-ACTIONS-01-S06
- **WHEN** scope失効後に古い検索結果または選択callbackが届く
- **THEN** 旧projectionを破棄し機密名・件数を表示せずdispatchしない

#### Scenario: ADD-DEVELOPER-RADIAL-ACTIONS-01-S07
- **WHEN** Worktree削除後に同名Worktreeが作成される
- **THEN** 旧ActionKeyを再bindせず明示再登録を要求する

#### Scenario: ADD-DEVELOPER-RADIAL-ACTIONS-01-S08
- **WHEN** Workspaceの確認後にrevision競合・Privacy開始がcommit前に発生する
- **THEN** 既存Workspaceの取消・再検証に従い勝手に適用しない
