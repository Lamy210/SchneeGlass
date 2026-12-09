## ADDED Requirements

### Requirement: Preserve Folder authority
型付きGlassは既存FolderのID、Bookmark、配置、Copy/Recoveryを保護しなければならない (SHALL)。

#### Scenario: Preserve Folder authority boundary
- **WHEN** 旧構成を読み込み未知kindまたは破損payloadを検出する
- **THEN** 書き込みせずread-only recoveryへ移行し旧backupを保つ

### Requirement: Named Workspace
Workspaceは安定ID、表示所属、配置、外観を保存し、適用前に差分を提示しなければならない (SHALL)。

#### Scenario: Named Workspace boundary
- **WHEN** 画面が切断されている、または別変更でrevisionが進んでいる
- **THEN** 部分適用せず再計画を要求し以前の状態を維持する

### Requirement: Session Shelf
Shelfは許可済みSnapshotの明示選択参照を最大32件保持し、元ファイルへの権限を新設してはならない (SHALL NOT)。

#### Scenario: Session Shelf boundary
- **WHEN** 参照先が置換された、または重複・33件目を登録する
- **THEN** 置換はUnavailable、重複はno-op、容量超過は拒否し原本を変えない

### Requirement: Plain Note
Noteはアプリ所有の有界plain textとして明示保存・取消・復旧を提供しなければならない (SHALL)。

#### Scenario: Plain Note boundary
- **WHEN** 上限超過、保存失敗、またはCAS競合が発生する
- **THEN** 既存Noteを維持し未保存を明示してdraftを回収可能にする

### Requirement: Smart view
Smart Glassは許可済みSnapshotに対する型付き条件を評価し原本を変更してはならない (SHALL NOT)。

#### Scenario: Smart view boundary
- **WHEN** 条件の型が不正、またはSnapshotがtruncatedである
- **THEN** 不正条件を拒否し部分結果を明示する

### Requirement: Explicit launcher
Launcherは明示ユーザー操作と検証済み対象に限定しなければならない (SHALL)。

#### Scenario: Explicit launcher boundary
- **WHEN** 未許可フォルダまたは未対応アプリを指定する
- **THEN** 起動を拒否し安全なFinder表示などの既存導線を提示する

### Requirement: Workspace rollback
Workspace適用は既存の排他・CAS・バックアップ境界を利用しなければならない (SHALL)。

#### Scenario: Workspace rollback boundary
- **WHEN** 保存またはOS配置反映が途中で失敗する
- **THEN** 確認済み状態を読み戻し部分/unknownを明示、無断再試行せず補償可能な範囲を提示する
