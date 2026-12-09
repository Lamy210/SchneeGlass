## Purpose

常駐負荷管理の観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 処理寿命
非表示Glassは不要な更新を停止し、必須の処理とScopeの整合を維持しなければならない (SHALL)。

#### Scenario: OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01-S01
- **WHEN** 非表示になる
- **THEN** 不要描画を休止

#### Scenario: OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01-S02
- **WHEN** 非表示中にCopy完了
- **THEN** 状態を保持しScopeを適切に解放

#### Scenario: OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01-S03
- **WHEN** 表示切替が連続
- **THEN** 古い完了を破棄

#### Scenario: OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01-S04
- **WHEN** memory pressure
- **THEN** cacheを解放し原本を変更しない
