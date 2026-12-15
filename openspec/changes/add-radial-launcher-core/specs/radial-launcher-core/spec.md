## Purpose
円形ランチャーの基本操作の観測可能な契約を定義する。既存の非破壊・権限・復旧条件を維持する。

## ADDED Requirements

### Requirement: ADD-RADIAL-LAUNCHER-CORE-01 円形表示と明示起動
システムは以下の各scenarioの結果を満たさなければならない (SHALL)。単一の一時overlayと共通Action Catalog。既存Launcher Glassの対象検証・handoffを再利用し、別の権限・保存経路を持たない。純粋geometry/state plannerは先行可能だが、製品統合は依存完了後。

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S01
- **WHEN** 有効なショートカットまたはメニューバーから起動する
- **THEN** 選択なしでoverlayを一つだけ表示し、起動前のアプリへ不要な入力を送らない

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S02
- **WHEN** 負座標・複数画面・画面端・小画面で開く
- **THEN** 有効表示領域内へ配置し、円が収まらなければリストに切替える

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S03
- **WHEN** 登録済み項目をクリックまたはEnterで確定する
- **THEN** 同一session/revisionと対象を再検証し、既存handoffを一度だけ呼ぶ

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S04
- **WHEN** Escape・focus喪失・sleep・画面構成変化・Privacy開始・終了が発生する
- **THEN** 未確定選択を破棄しoverlayとmonitorを解放する

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S05
- **WHEN** 古いcallback・対象消失・重複確定・handoff結果不明が生じる
- **THEN** 追加dispatchを拒否し明示状態を表示する。自動retryしない

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S06
- **WHEN** VoiceOver・キーボードのみ・Reduce Motionで使用する
- **THEN** 等価なリスト、ラベル、方向キー、Enter、Escapeを提供する
