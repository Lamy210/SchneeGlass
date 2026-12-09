## Purpose

Worktreeの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-WORKTREE-OBSERVATION-01 Worktree識別
Worktree一覧は権限と実体を検証し、branch名単独をidentityにしてはならない (SHALL NOT)。

#### Scenario: ADD-WORKTREE-OBSERVATION-01-S01
- **WHEN** 同名branchの別repo
- **THEN** 別グループ

#### Scenario: ADD-WORKTREE-OBSERVATION-01-S02
- **WHEN** gitdirが許可外
- **THEN** Unavailable

#### Scenario: ADD-WORKTREE-OBSERVATION-01-S03
- **WHEN** worktreeが消失
- **THEN** 再接続を要求し自動retargetしない

#### Scenario: ADD-WORKTREE-OBSERVATION-01-S04
- **WHEN** 有効対象を明示選択
- **THEN** 既存handoffで開く
