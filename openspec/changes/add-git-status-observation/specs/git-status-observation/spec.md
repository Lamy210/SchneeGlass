## Purpose

Git状態・badgeの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-GIT-STATUS-OBSERVATION-01 状態観測
Git状態は許可済みrepoから取得し観測失敗をCleanと表示してはならない (SHALL NOT)。

#### Scenario: ADD-GIT-STATUS-OBSERVATION-01-S01
- **WHEN** stagedとunstagedが混在
- **THEN** 個別表示

#### Scenario: ADD-GIT-STATUS-OBSERVATION-01-S02
- **WHEN** detachedまたはunborn
- **THEN** branch状態を区別

#### Scenario: ADD-GIT-STATUS-OBSERVATION-01-S03
- **WHEN** 非UTF8や不正record
- **THEN** 安全な表示またはUnknown

#### Scenario: ADD-GIT-STATUS-OBSERVATION-01-S04
- **WHEN** timeout
- **THEN** 子process回収とStale表示

#### Scenario: ADD-GIT-STATUS-OBSERVATION-01-S05
- **WHEN** snapshot identityが変化
- **THEN** 古いbadgeを破棄
