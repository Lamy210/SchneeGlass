## Purpose

操作IPC PoCの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: EVALUATE-AUTHENTICATED-LOCAL-IPC-01 認証の証明
操作IPCは独立の認証とscopeを証明するまで製品に公開してはならない (SHALL NOT)。

#### Scenario: EVALUATE-AUTHENTICATED-LOCAL-IPC-01-S01
- **WHEN** 同一UID未pair
- **THEN** 拒否

#### Scenario: EVALUATE-AUTHENTICATED-LOCAL-IPC-01-S02
- **WHEN** 観測credentialで接続
- **THEN** 拒否

#### Scenario: EVALUATE-AUTHENTICATED-LOCAL-IPC-01-S03
- **WHEN** 再起動・失効
- **THEN** 旧session/grant無効

#### Scenario: EVALUATE-AUTHENTICATED-LOCAL-IPC-01-S04
- **WHEN** 証明不十分
- **THEN** NO-GOとoffline維持
