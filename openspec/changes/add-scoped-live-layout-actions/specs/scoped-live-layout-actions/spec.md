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

### Requirement: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-02 最小公開と結果分類
Live Layoutは実装・検証済みのscope付きread/preview/applyだけを公開し、privacyとcommit結果を区別しなければならない (SHALL)。

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-02-S01
- **WHEN** 対象外IDまたはpath/Note/Agent情報を要求
- **THEN** 拒否し情報を返さない

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-02-S02
- **WHEN** Privacy Mode有効
- **THEN** 新規read/apply拒否、承認失効

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-02-S03
- **WHEN** 承認消費直後にcommit失敗
- **THEN** 消費成功を適用成功と表示しない

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-02-S04
- **WHEN** commit結果不明の再送
- **THEN** 自動再適用せず新規計画・承認要求

#### Scenario: ADD-SCOPED-LIVE-LAYOUT-ACTIONS-02-S05
- **WHEN** exact current stateとactual一致
- **THEN** committed_and_verified
