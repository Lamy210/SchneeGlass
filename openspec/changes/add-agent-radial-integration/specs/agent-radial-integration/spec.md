## Purpose
Agent Ringの観測可能な契約を定義する。既存の非破壊・権限・復旧条件を維持する。

## ADDED Requirements

### Requirement: ADD-AGENT-RADIAL-INTEGRATION-01 観測専用Agent Ring
システムは以下の各scenarioの結果を満たさなければならない (SHALL)。Claude Code/OpenCode等の認証済み観測sourceを既存Agent観測・Attention Inboxから表示。セッション制御や承認代行を追加しない。

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S01
- **WHEN** 認証済みsourceから現在の状態が届く
- **THEN** 既存projectionとbudgetの範囲で状態とfreshnessを表示する

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S02
- **WHEN** 契約済みheartbeat欠落・再接続・ID再利用が発生する
- **THEN** stale/unknownを表示し旧generationを操作対象にしない

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S03
- **WHEN** 入力待ちAgentを選択する
- **THEN** 既存詳細表示または明示登録済みapp handoffのみを行う

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S04
- **WHEN** 承認・prompt送信・停止・再実行が要求される
- **THEN** 操作を実行せず、承認代行をしない

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S05
- **WHEN** Privacy開始・source失効・過負荷が生じる
- **THEN** Privacyはdeny/mask、source失効は旧projection破棄、過負荷だけをPartialとして区別し既存copy/recoveryを妨げない

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S06
- **WHEN** StopまたはPermissionRequestだけを観測する
- **THEN** turn stoppedまたはAttention候補として表示しDone・承認済みと推論しない

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S07
- **WHEN** heartbeat契約のないsourceが無通信になる
- **THEN** Last observed/UnknownのみとしStaleやDoneを独自推論しない

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S08
- **WHEN** sequence gap・順序不明・Status Line単独が発生する
- **THEN** 観測正本のUnknownまたはmetricsを維持し稼働状態を復旧しない

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S09
- **WHEN** SessionEnd後の遅延event・source epoch更新・旧generationが届く
- **THEN** 旧projection/選択を破棄しセッションを復活させない

#### Scenario: ADD-AGENT-RADIAL-INTEGRATION-01-S10
- **WHEN** 未承認source/versionまたはPrivacy中の観測を受ける
- **THEN** 前者はUnsupported、後者はdeny/maskとし機密名・件数を漏らさない
