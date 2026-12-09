## Purpose

Live layout操作の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 操作権限
認証済みsessionとserver-held scope、30秒未満の一回限りのnative承認を要求しなければならない (SHALL)。

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01-S01
- **WHEN** 正しいplanとscopeで期限内
- **THEN** 一度だけ適用してread-back

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01-S02
- **WHEN** 30秒到達またはreplay
- **THEN** 拒否

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01-S03
- **WHEN** human drag/topology変更
- **THEN** commit前拒否

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01-S04
- **WHEN** revokeとapplyが競合
- **THEN** commit境界前は拒否、境界後は結果を確認

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01-S05
- **WHEN** OS反映が失敗
- **THEN** partial/unknown、無断retryなし

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01-S06
- **WHEN** 未実装actionまたはraw path/shell
- **THEN** 広告・実行しない
