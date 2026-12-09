## Purpose

PR・CI観測の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-READONLY-SCM-OBSERVATION-01 SCM証跡
PR/CI観測はhead、base、integration SHA、required check、review、観測時刻を区別しなければならない (SHALL)。

#### Scenario: ADD-READONLY-SCM-OBSERVATION-01-S01
- **WHEN** 現HEADのcheck成功
- **THEN** Head Passedのみ

#### Scenario: ADD-READONLY-SCM-OBSERVATION-01-S02
- **WHEN** baseが更新
- **THEN** Integration Unverified

#### Scenario: ADD-READONLY-SCM-OBSERVATION-01-S03
- **WHEN** 現組合せのmerge CI成功
- **THEN** Integration Passed、merge許可とは断定しない

#### Scenario: ADD-READONLY-SCM-OBSERVATION-01-S04
- **WHEN** required check情報欠損
- **THEN** Unknown

#### Scenario: ADD-READONLY-SCM-OBSERVATION-01-S05
- **WHEN** 403/429/redirect
- **THEN** 通信を停止またはbounded backoffし秘密非出力

### Requirement: ADD-READONLY-SCM-OBSERVATION-02 統合証拠と失効
SCMは現在のhead/base/integrationの対応とrequired/review情報を区別し、欠損時にマージ許可を断定してはならない (SHALL NOT)。

#### Scenario: ADD-READONLY-SCM-OBSERVATION-02-S01
- **WHEN** merge SHA対応をproviderが証明しない
- **THEN** Integration Unverified

#### Scenario: ADD-READONLY-SCM-OBSERVATION-02-S02
- **WHEN** ページ途中失敗
- **THEN** Partial

#### Scenario: ADD-READONLY-SCM-OBSERVATION-02-S03
- **WHEN** token revoke
- **THEN** private cache/表示を無効化

#### Scenario: ADD-READONLY-SCM-OBSERVATION-02-S04
- **WHEN** required checkの由来不明
- **THEN** Unknown
