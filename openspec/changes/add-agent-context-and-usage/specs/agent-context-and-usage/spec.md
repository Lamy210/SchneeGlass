## Purpose

Context・Usageの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-AGENT-CONTEXT-AND-USAGE-01 利用量の由来
Contextと利用枠は提供元、範囲、時刻と単位を表示し未知値を0に変換してはならない (SHALL NOT)。

#### Scenario: ADD-AGENT-CONTEXT-AND-USAGE-01-S01
- **WHEN** statuslineに利用枠なし
- **THEN** Unknown

#### Scenario: ADD-AGENT-CONTEXT-AND-USAGE-01-S02
- **WHEN** 同じaccount枠を2 session報告
- **THEN** 合算しない

#### Scenario: ADD-AGENT-CONTEXT-AND-USAGE-01-S03
- **WHEN** 異なるaccountを確認できない
- **THEN** 分離不明を明示

#### Scenario: ADD-AGENT-CONTEXT-AND-USAGE-01-S04
- **WHEN** 推定costのみ
- **THEN** 実請求と区別

#### Scenario: ADD-AGENT-CONTEXT-AND-USAGE-01-S05
- **WHEN** PreCompactのみ受信
- **THEN** 完了を断定しない

### Requirement: ADD-AGENT-CONTEXT-AND-USAGE-02 計測の分離
metricsはsource epoch、scope、単位、計測時刻に束縛し、異なる意味の値を集計してはならない (SHALL NOT)。

#### Scenario: ADD-AGENT-CONTEXT-AND-USAGE-02-S01
- **WHEN** 新しいsampleにfieldがない
- **THEN** Unknownとlast observedを分離

#### Scenario: ADD-AGENT-CONTEXT-AND-USAGE-02-S02
- **WHEN** 別epochの累積counter
- **THEN** 差分を算出しない

#### Scenario: ADD-AGENT-CONTEXT-AND-USAGE-02-S03
- **WHEN** 不正percentや負数
- **THEN** 拒否

#### Scenario: ADD-AGENT-CONTEXT-AND-USAGE-02-S04
- **WHEN** account不明の複数quota
- **THEN** 合算しない
