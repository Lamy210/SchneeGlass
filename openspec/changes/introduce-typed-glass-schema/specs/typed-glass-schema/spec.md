## Purpose

型付き構成の移行の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: INTRODUCE-TYPED-GLASS-SCHEMA-01 型移行
既存Folder契約を保持し未知kind/schemaに対して破壊的に書き込んではならない (SHALL NOT)。

#### Scenario: INTRODUCE-TYPED-GLASS-SCHEMA-01-S01
- **WHEN** 有効な旧構成を移行
- **THEN** ID、bookmark、配置を保持してread-back

#### Scenario: INTRODUCE-TYPED-GLASS-SCHEMA-01-S02
- **WHEN** 未知kindを読む
- **THEN** read-only recovery、元bytes保全

#### Scenario: INTRODUCE-TYPED-GLASS-SCHEMA-01-S03
- **WHEN** CAS競合
- **THEN** 旧構成を維持

#### Scenario: INTRODUCE-TYPED-GLASS-SCHEMA-01-S04
- **WHEN** commit直後にcrash
- **THEN** 決定済み世代を復旧し混在させない
