## ADDED Requirements

### Requirement: Layout and recovery
Glassの配置計画はロック、最小サイズ、画面の可視領域、revisionを守り、明示操作時だけ適用しなければならない (SHALL)。

#### Scenario: Layout and recovery boundary
- **WHEN** ロック済みGlassまたは切断された画面を含む計画を適用する
- **THEN** 変更を拒否し既存配置を保つ。再接続時は検証済み復元計画のみ提示する

### Requirement: Peek and collapse
製品は一時Peekと折りたたみを提供し、ファイル操作や永続配置の意味を変えてはならない (SHALL NOT)。

#### Scenario: Peek and collapse boundary
- **WHEN** Peekを解除する、または折りたたみ中にコピーが完了する
- **THEN** 元の可視状態を復元しコピーの状態を失わない

### Requirement: Appearance transaction
外観変更はプレビュー、取消、保存を区別し、画像効果は既存の検証済み画像に限定しなければならない (SHALL)。

#### Scenario: Appearance transaction boundary
- **WHEN** 画像調整中にSaveが失敗する
- **THEN** 成功表示せず既存設定・画像参照を維持し再試行または取消が可能

### Requirement: Bounded search
横断検索はユーザーが許可した現在のSnapshotの範囲、上限、鮮度を表示しなければならない (SHALL)。

#### Scenario: Bounded search boundary
- **WHEN** 500件制限でSnapshotが切り詰められている
- **THEN** 結果が全ファイルを網羅しないことを表示し未許可rootを探索しない

### Requirement: Privacy masking
明示Privacy Modeは対象Glassの名前・アイコン・プレビュー・通知内容をマスクしなければならない (SHALL)。

#### Scenario: Privacy masking boundary
- **WHEN** Privacy Mode中にSnapshotが更新される
- **THEN** 新規項目もマスクされ、外部アプリの画面共有保護は保証しない

### Requirement: Resource lifecycle
非表示Glassは不要な描画・周期更新を抑え、処理中の安全なCopyとRecoveryを維持しなければならない (SHALL)。

#### Scenario: Resource lifecycle boundary
- **WHEN** 表示切替が連続し処理中のCopyがある
- **THEN** 古い描画結果を破棄しCopy完了を取りこぼさずScopeを解放する

### Requirement: File navigation
新たな階層閲覧を有効にする場合は許可済みroot内でchild identityとscopeを再検証しなければならない (SHALL)。

#### Scenario: File navigation boundary
- **WHEN** aliasまたはsymlinkがroot外を参照する
- **THEN** 遷移を拒否して現在のSnapshotとCopy destinationを維持する
