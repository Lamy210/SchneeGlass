## Purpose
スロット・階層・複数Ring設定の観測可能な契約を定義する。既存の非破壊・権限・復旧条件を維持する。

## ADDED Requirements

### Requirement: ADD-RADIAL-LAUNCHER-CUSTOMIZATION-01 安全な設定編集
システムは以下の各scenarioの結果を満たさなければならない (SHALL)。明示的な登録・並べ替え・複数Ring切替。既存typed schemaの採用済みwriterを使う。dropで原本移動・コピー・実行はしない。

#### Scenario: ADD-RADIAL-LAUNCHER-CUSTOMIZATION-01-S01
- **WHEN** ユーザーが登録済み対象をdropし配置を変更する
- **THEN** preview後の明示Saveのみ設定を更新し、対象原本は変更しない

#### Scenario: ADD-RADIAL-LAUNCHER-CUSTOMIZATION-01-S02
- **WHEN** 重複ID・循環・上限超過・未許可scheme・未知Actionが入力される
- **THEN** 変更全体を拒否し現行設定を保持する

#### Scenario: ADD-RADIAL-LAUNCHER-CUSTOMIZATION-01-S03
- **WHEN** Cancelまたは保存競合・disk failureが発生する
- **THEN** 未確定draftを破棄または明示失敗とし、既存設定を維持する

#### Scenario: ADD-RADIAL-LAUNCHER-CUSTOMIZATION-01-S04
- **WHEN** 旧設定・壊れた設定・未来schemaで起動する
- **THEN** 既存migration/recoveryに従い、未知設定を実行・上書きしない

#### Scenario: ADD-RADIAL-LAUNCHER-CUSTOMIZATION-01-S05
- **WHEN** Ringを切り替えたり項目を削除する
- **THEN** 旧revisionの選択を失効させ、重複表示名でも安定IDで識別する
