## ADDED Requirements

### Requirement: Composite developer views
Developer Glassは各観測機能のavailabilityとfreshnessを維持して合成しなければならない (SHALL)。

#### Scenario: Composite developer views boundary
- **WHEN** GitまたはAgent adapterがNO-GO/Unavailableである
- **THEN** 該当modeのみ非対応としFolderや外部handoffを維持する

### Requirement: Spec and prompt workflow
Spec/Prompt/Taskは明示選択されたファイルとアプリ所有の下書きに限定しなければならない (SHALL)。

#### Scenario: Spec and prompt workflow boundary
- **WHEN** 選択ファイルを含むプロンプトを組み立てる
- **THEN** 対象と内容をpreviewしユーザーの明示Copyのみ実行する。自動送信しない

### Requirement: Read only SCM
SCM連携は承認済みhostと最小読取権限を使用しなければならない (SHALL)。

#### Scenario: Read only SCM boundary
- **WHEN** credential失効、redirect、Rate Limitまたは403を受ける
- **THEN** 認証情報を漏らさずUnavailable/Staleとしbounded backoffを行う

### Requirement: Exact head evidence
PR/CI状態は観測対象のhead SHAと一致する証跡を区別しなければならない (SHALL)。

#### Scenario: Exact head evidence boundary
- **WHEN** 以前のheadでCIが成功した後新規commitがpushされる
- **THEN** 新headを未検証として表示し旧成功をマージ可能の根拠にしない

### Requirement: Provider team metadata
Team/Subagentの表示はproviderが明示提供した識別・状態に限定しなければならない (SHALL)。

#### Scenario: Provider team metadata boundary
- **WHEN** 子agentの状態が未提供、または同じファイルを別agentが変更する
- **THEN** Unknownと重複可能性を明示し完了/merge conflictを断定しない

### Requirement: External handoff
IDE/Terminal/PRへの導線はユーザーの明示操作で検証済み対象に限定しなければならない (SHALL)。

#### Scenario: External handoff boundary
- **WHEN** 対象worktreeが欠損し以前のlinkが残っている
- **THEN** 起動を拒否し再登録を求める
