## Purpose

仕様検証CIの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-OPENSPEC-VALIDATION-CI-01 検証の失敗閉鎖
CIは固定CLIで全仕様を検証し異常時に失敗しなければならない (SHALL)。

#### Scenario: ADD-OPENSPEC-VALIDATION-CI-01-S01
- **WHEN** 正常な仕様を検証する
- **THEN** 終了コード0と対象を記録

#### Scenario: ADD-OPENSPEC-VALIDATION-CI-01-S02
- **WHEN** 不正scenarioを含むfixtureを検証する
- **THEN** 非0を確認し検証を省略しない

#### Scenario: ADD-OPENSPEC-VALIDATION-CI-01-S03
- **WHEN** 配布digestが異なる
- **THEN** CLIを実行せずCIを失敗させる
