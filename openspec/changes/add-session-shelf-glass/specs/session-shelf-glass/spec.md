## Purpose

Shelfの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-SESSION-SHELF-GLASS-01 Shelf参照
Shelfはセッション内の仮想参照のみを扱い新たなファイル権限を作成してはならない (SHALL NOT)。

#### Scenario: ADD-SESSION-SHELF-GLASS-01-S01
- **WHEN** 有効項目をPin
- **THEN** 登録成功

#### Scenario: ADD-SESSION-SHELF-GLASS-01-S02
- **WHEN** 重複Pin
- **THEN** 件数不変

#### Scenario: ADD-SESSION-SHELF-GLASS-01-S03
- **WHEN** 32件目
- **THEN** 成功

#### Scenario: ADD-SESSION-SHELF-GLASS-01-S04
- **WHEN** 33件目
- **THEN** 拒否

#### Scenario: ADD-SESSION-SHELF-GLASS-01-S05
- **WHEN** 元ファイル置換
- **THEN** Unavailable

#### Scenario: ADD-SESSION-SHELF-GLASS-01-S06
- **WHEN** scope失効
- **THEN** 開けない

#### Scenario: ADD-SESSION-SHELF-GLASS-01-S07
- **WHEN** 再起動
- **THEN** 参照は消失

#### Scenario: ADD-SESSION-SHELF-GLASS-01-S08
- **WHEN** Unpin
- **THEN** 原本不変
