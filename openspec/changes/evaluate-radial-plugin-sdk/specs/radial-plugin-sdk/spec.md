## Purpose
拡張SDKの隔離評価の観測可能な契約を定義する。既存の非破壊・権限・復旧条件を維持する。

## ADDED Requirements

### Requirement: EVALUATE-RADIAL-PLUGIN-SDK-01 SDK境界の評価
システムは以下の各scenarioの結果を満たさなければならない (SHALL)。SDKの採用可否をsynthetic fixtureのみで評価。第三者コードのロード、動的実行、本番IPC、新権限、Action Chainの実装は含まない。

#### Scenario: EVALUATE-RADIAL-PLUGIN-SDK-01-S01
- **WHEN** 合成descriptorを入力する
- **THEN** allowlistとversion/size/IDを検証し、任意コードを実行せずに候補を評価する

#### Scenario: EVALUATE-RADIAL-PLUGIN-SDK-01-S02
- **WHEN** 未知field・偽identity・過大descriptor・任意commandを入力する
- **THEN** 拒否し、既存機能に副作用がないことを検証する

#### Scenario: EVALUATE-RADIAL-PLUGIN-SDK-01-S03
- **WHEN** 拡張の失効・version不一致・異常終了を模擬する
- **THEN** 拡張だけを無効化し既存Ringへfallbackする

#### Scenario: EVALUATE-RADIAL-PLUGIN-SDK-01-S04
- **WHEN** 隔離・認可・資源上限を実証できない
- **THEN** NO-GOまたはINCONCLUSIVEを証跡付きで記録し本番導入を行わない

#### Scenario: EVALUATE-RADIAL-PLUGIN-SDK-01-S05
- **WHEN** 評価が完了する
- **THEN** 宣言型descriptorだけの判定範囲と残余riskを記録し、外部processの認証・隔離は未証明として別PoCへ延期する

#### Scenario: EVALUATE-RADIAL-PLUGIN-SDK-01-S06
- **WHEN** descriptorが既存ActionKeyを偽装し未知generationを指定する
- **THEN** 自己申告identityを信頼せず拒否する

#### Scenario: EVALUATE-RADIAL-PLUGIN-SDK-01-S07
- **WHEN** 宣言型fixtureがすべて成功する
- **THEN** 外部processの認証・隔離・実行権限は未証明のまま維持し製品pluginを有効化しない
