## Purpose

横断検索・閲覧の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-CROSS-GLASS-SEARCH-01 有界検索
横断検索は許可済みSnapshotの範囲と鮮度を表示しなければならない (SHALL)。

#### Scenario: ADD-CROSS-GLASS-SEARCH-01-S01
- **WHEN** 登録済み2 rootに一致項目がある
- **THEN** 該当項目だけ表示

#### Scenario: ADD-CROSS-GLASS-SEARCH-01-S02
- **WHEN** Snapshotが500件でtruncated
- **THEN** 部分結果を明示

#### Scenario: ADD-CROSS-GLASS-SEARCH-01-S03
- **WHEN** 権限が失効
- **THEN** 結果を除外し開かない

#### Scenario: ADD-CROSS-GLASS-SEARCH-01-S04
- **WHEN** ファイルが置換
- **THEN** 旧identityで操作しない
