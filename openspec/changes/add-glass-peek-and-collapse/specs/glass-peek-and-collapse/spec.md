## Purpose

Peek・折りたたみの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-GLASS-PEEK-AND-COLLAPSE-01 一時表示
Peekと折りたたみは既存配置と処理中のCopyを変更してはならない (SHALL NOT)。

#### Scenario: ADD-GLASS-PEEK-AND-COLLAPSE-01-S01
- **WHEN** Peekを開始して解除する
- **THEN** 元の表示状態に戻る

#### Scenario: ADD-GLASS-PEEK-AND-COLLAPSE-01-S02
- **WHEN** 折りたたみ中にCopyが完了する
- **THEN** 折りたたみ状態のまま完了を保持

#### Scenario: ADD-GLASS-PEEK-AND-COLLAPSE-01-S03
- **WHEN** Peek中にGlassが削除される
- **THEN** 削除済み対象を復活させない
