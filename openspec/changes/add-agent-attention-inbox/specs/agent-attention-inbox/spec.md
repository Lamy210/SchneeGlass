## Purpose

Attention通知の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-AGENT-ATTENTION-INBOX-01 通知状態
Attentionは観測された要求を重複排除し、解決の証拠なしに承認済みとしない (SHALL NOT)。

#### Scenario: ADD-AGENT-ATTENTION-INBOX-01-S01
- **WHEN** 権限要求を観測
- **THEN** 確認候補として表示

#### Scenario: ADD-AGENT-ATTENTION-INBOX-01-S02
- **WHEN** 同一イベント再送
- **THEN** 通知を増やさない

#### Scenario: ADD-AGENT-ATTENTION-INBOX-01-S03
- **WHEN** 対応する解決イベントなし
- **THEN** 未確認として期限経過表示

#### Scenario: ADD-AGENT-ATTENTION-INBOX-01-S04
- **WHEN** SessionEnd
- **THEN** 終了で閉じるが承認済みにしない

#### Scenario: ADD-AGENT-ATTENTION-INBOX-01-S05
- **WHEN** 通知クリック
- **THEN** 検証済み元client導線のみ

### Requirement: ADD-AGENT-ATTENTION-INBOX-02 解決状態の証拠
Attentionのdismiss、expiry、session終了は承認済みを意味してはならない (SHALL NOT)。

#### Scenario: ADD-AGENT-ATTENTION-INBOX-02-S01
- **WHEN** ユーザーが通知dismiss
- **THEN** 未確認のまま非表示

#### Scenario: ADD-AGENT-ATTENTION-INBOX-02-S02
- **WHEN** 通知が期限切れ
- **THEN** 期限切れ未確認

#### Scenario: ADD-AGENT-ATTENTION-INBOX-02-S03
- **WHEN** 対応する解決イベントが存在しない
- **THEN** 解決を断定しない

#### Scenario: ADD-AGENT-ATTENTION-INBOX-02-S04
- **WHEN** 対象Terminalのidentityが確認不能
- **THEN** 安全なプロジェクト導線のみ
