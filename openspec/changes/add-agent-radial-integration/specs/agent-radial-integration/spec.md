## Purpose
Agent Ringの観測可能な契約を定義する。既存の非破壊・権限・復旧条件を維持する。

## ADDED Requirements

### Requirement: ADD-AGENT-RADIAL-INTEGRATION-01 観測専用Agent Ring
システムは以下の各scenarioの結果を満たさなければならない (SHALL)。Claude Code/OpenCode等の認証済み観測sourceを既存Agent観測・Attention Inboxから表示。セッション制御や承認代行を追加しない。

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S01
- **WHEN** 認証済みsourceから現在の状態が届く
- **THEN** 既存projectionとbudgetの範囲で状態とfreshnessを表示する

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S02
- **WHEN** heartbeat欠落・再接続・ID再利用が発生する
- **THEN** stale/unknownを表示し旧generationを操作対象にしない

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S03
- **WHEN** 入力待ちAgentを選択する
- **THEN** 既存詳細表示または明示登録済みapp handoffのみを行う

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S04
- **WHEN** 承認・prompt送信・停止・再実行が要求される
- **THEN** 操作を実行せず、承認代行をしない

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S05
- **WHEN** Privacy開始・source失効・過負荷が生じる
- **THEN** 候補をmask/denyまたはPartialにし、既存copy/recoveryを妨げない
