## Purpose

仕様正本・既存契約の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ESTABLISH-OPENSPEC-BASELINE-01 正本の一貫性
実装済み仕様と提案を区別し、採用済みADRとの衝突は実装前に解決しなければならない (SHALL)。

#### Scenario: ESTABLISH-OPENSPEC-BASELINE-01-S01
- **WHEN** 既存契約と提案が衝突する
- **THEN** 提案をBlockedにし既存契約を維持

#### Scenario: ESTABLISH-OPENSPEC-BASELINE-01-S02
- **WHEN** 実装証跡がない
- **THEN** Baselineを更新せずUnknownと記録

### Requirement: ESTABLISH-OPENSPEC-BASELINE-02 証跡の正本
機能台帳は個別証跡がない候補をImplementedと表示してはならない (SHALL NOT)。

#### Scenario: ESTABLISH-OPENSPEC-BASELINE-02-S01
- **WHEN** 候補に既存PRのみがある
- **THEN** 候補/要照合

#### Scenario: ESTABLISH-OPENSPEC-BASELINE-02-S02
- **WHEN** 実装・採用spec・テスト証拠が揃う
- **THEN** review後にImplementedを記録
