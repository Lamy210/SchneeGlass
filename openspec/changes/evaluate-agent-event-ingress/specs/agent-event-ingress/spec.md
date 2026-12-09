## Purpose

観測専用IPC PoCの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: EVALUATE-AGENT-EVENT-INGRESS-01 観測非干渉
観測PoCは元クライアントの実行・承認結果を変えてはならない (SHALL NOT)。

#### Scenario: EVALUATE-AGENT-EVENT-INGRESS-01-S01
- **WHEN** 受信先が未起動
- **THEN** 送信を有界で諦め元動作継続

#### Scenario: EVALUATE-AGENT-EVENT-INGRESS-01-S02
- **WHEN** queue満杯
- **THEN** dropし追加出力なし

#### Scenario: EVALUATE-AGENT-EVENT-INGRESS-01-S03
- **WHEN** 既存hookが許可/拒否を返す
- **THEN** 結果を保存

#### Scenario: EVALUATE-AGENT-EVENT-INGRESS-01-S04
- **WHEN** peer認証を証明できない
- **THEN** NO-GOまたは手動importのみ
