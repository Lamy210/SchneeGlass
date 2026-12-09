## Purpose

Session状態の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-AGENT-SESSION-OBSERVATION-01 観測状態
Sessionは観測事実と鮮度を区別し、未観測をIdleまたはDoneと表示してはならない (SHALL NOT)。

#### Scenario: ADD-AGENT-SESSION-OBSERVATION-01-S01
- **WHEN** SessionStart
- **THEN** 観測開始

#### Scenario: ADD-AGENT-SESSION-OBSERVATION-01-S02
- **WHEN** Stop
- **THEN** ターン停止を表示しタスク完了とはしない

#### Scenario: ADD-AGENT-SESSION-OBSERVATION-01-S03
- **WHEN** 順序逆転
- **THEN** 新しい状態を保つ

#### Scenario: ADD-AGENT-SESSION-OBSERVATION-01-S04
- **WHEN** SessionEnd
- **THEN** 終了、遅延イベントで復活しない

#### Scenario: ADD-AGENT-SESSION-OBSERVATION-01-S05
- **WHEN** 無通信
- **THEN** Last observed/Unknown

#### Scenario: ADD-AGENT-SESSION-OBSERVATION-01-S06
- **WHEN** 明示再開
- **THEN** 新generationで区別
