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

### Requirement: EVALUATE-GIT-READONLY-ADAPTER-02 読み取り証拠
PoCは許可操作の固定化と禁止領域アクセス・一時書込・外部process・通信の観測手段を検証しなければならない (SHALL)。

#### Scenario: EVALUATE-GIT-READONLY-ADAPTER-02-S01
- **WHEN** negative controlで禁止アクセスを発生させる
- **THEN** 観測器が検知

#### Scenario: EVALUATE-GIT-READONLY-ADAPTER-02-S02
- **WHEN** before/after hashのみ一致
- **THEN** 証拠不足としてINCONCLUSIVE

#### Scenario: EVALUATE-GIT-READONLY-ADAPTER-02-S03
- **WHEN** partial cloneでlazy fetchを検出
- **THEN** NO-GO

#### Scenario: EVALUATE-GIT-READONLY-ADAPTER-02-S04
- **WHEN** 選定versionと異なる環境
- **THEN** 再検証までUnsupported
