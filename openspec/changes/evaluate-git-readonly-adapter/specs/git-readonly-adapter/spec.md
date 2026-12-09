## Purpose

Git副作用隔離PoCの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: EVALUATE-GIT-READONLY-ADAPTER-01 隔離判定
Git観測のread-only証明は合成fixtureだけで行いGO/NO-GOを記録しなければならない (SHALL)。

#### Scenario: EVALUATE-GIT-READONLY-ADAPTER-01-S01
- **WHEN** 全許可操作で副作用なしと確認
- **THEN** owner reviewへ

#### Scenario: EVALUATE-GIT-READONLY-ADAPTER-01-S02
- **WHEN** 外部実行や変更を検出
- **THEN** NO-GO、handoffのみ

#### Scenario: EVALUATE-GIT-READONLY-ADAPTER-01-S03
- **WHEN** 観測手段が不十分
- **THEN** INCONCLUSIVEとして製品統合禁止
