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

### Requirement: EVALUATE-AUTHENTICATED-LOCAL-IPC-02 独立認証
操作IPCは認証前のendpoint/peer確認、接続予算、独立credentialとscopeを実証しなければならない (SHALL)。

#### Scenario: EVALUATE-AUTHENTICATED-LOCAL-IPC-02-S01
- **WHEN** 偽endpointに接続
- **THEN** 秘密を送らない

#### Scenario: EVALUATE-AUTHENTICATED-LOCAL-IPC-02-S02
- **WHEN** 認証前flood
- **THEN** bounded reject/cleanup

#### Scenario: EVALUATE-AUTHENTICATED-LOCAL-IPC-02-S03
- **WHEN** 配布署名条件がPoCと異なる
- **THEN** Unsupported

#### Scenario: EVALUATE-AUTHENTICATED-LOCAL-IPC-02-S04
- **WHEN** peer proofまたはsecret配布を証明できない
- **THEN** INCONCLUSIVEで本番禁止
