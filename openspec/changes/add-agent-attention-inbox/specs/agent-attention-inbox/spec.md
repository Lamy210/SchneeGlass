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
