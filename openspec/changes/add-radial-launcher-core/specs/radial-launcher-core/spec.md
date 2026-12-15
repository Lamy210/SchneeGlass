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
- **THEN** 共通契約の確定境界を通過したActionだけを一度dispatchする

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S04
- **WHEN** Escape・focus喪失・sleep・画面構成変化・Privacy開始・終了が発生する
- **THEN** 未確定選択を破棄しoverlayとmonitorを解放する

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S05
- **WHEN** 古いcallback・対象消失・重複確定・handoff結果不明が生じる
- **THEN** 旧sessionのcallbackを無視し、対象消失はrejected、結果不明はunknownとし自動retryしない

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S06
- **WHEN** VoiceOver・キーボードのみ・Reduce Motionで使用する
- **THEN** 等価なリスト、ラベル、方向キー、Enter、Escapeを提供する

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S07
- **WHEN** visibility shortcutのKeyUpまたは既に終了したRadial sessionのcallbackが届く
- **THEN** Radialを起動・確定せず、既存visibilityの動作は変えない

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S08
- **WHEN** 再検証待機中にPrivacy開始が先に直列化される
- **THEN** 未確定tokenを失効しdispatch回数は0、機密projectionを除去する

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S09
- **WHEN** 再検証待機中にscope失効が先に直列化される
- **THEN** 未確定tokenを失効しdispatch回数は0

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S10
- **WHEN** handoff開始後に取消・Privacy開始が届く
- **THEN** 新規dispatchを拒否し表示を秘匿、既に渡した操作の取消を保証しない

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S11
- **WHEN** OS handoffの受理・明示失敗・timeoutを別fixtureで発生させる
- **THEN** それぞれaccepted_by_OS・failed・unknownとし、成功推論・自動retryを行わない

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S12
- **WHEN** 旧Action IDと異なるgenerationの対象が存在する
- **THEN** 名前やIDのみで再解決せずrejectedとする

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S13
- **WHEN** NaN・無限大・不正frame・座標端点上限超過・1pt未満innerRadiusを個別入力する
- **THEN** 選択不能として拒否しdispatchしない

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S14
- **WHEN** 画面clamp後に角度wrap・dead zone・外周境界・空slotを検証する
- **THEN** 共通geometry契約に従い描画とhit testが同じrevisionを参照する

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S15
- **WHEN** Privacy有効時にRing・一覧・VoiceOver・ログ・通知を観測する
- **THEN** 各surfaceで秘匿対象の名称・件数・選択・キャッシュを露出せず実行を拒否する

#### Scenario: ADD-RADIAL-LAUNCHER-CORE-01-S16
- **WHEN** 内部view・Workspace・外部handoffの各Actionを確定する
- **THEN** 型別の既存Use Caseと結果を使い、別種の成功へ変換しない
