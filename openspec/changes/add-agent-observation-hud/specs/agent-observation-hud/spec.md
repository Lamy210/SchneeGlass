## ADDED Requirements

### Requirement: Opt in source
Agent観測はユーザーが明示連携したsourceだけを受け入れなければならない (SHALL)。

#### Scenario: Opt in source boundary
- **WHEN** 未登録送信元、失効したsource、または無効schemaが送信する
- **THEN** 受領を拒否し設定・session・権限を変更しない

### Requirement: Non-interfering hooks
観測連携はClaude Codeの既存Hooks・Status Line・permission decisionを変更してはならない (SHALL NOT)。

#### Scenario: Non-interfering hooks boundary
- **WHEN** HUDが停止またはqueue満杯でイベント送信に失敗する
- **THEN** 元の開発フローを阻害せず観測欠落を表示し承認を代行しない

### Requirement: Session state and freshness
Session状態は実際に観測したイベントと鮮度に基づき、未観測をIdle/Doneとみなしてはならない (SHALL NOT)。

#### Scenario: Session state and freshness boundary
- **WHEN** Stop、順序逆転、欠落、またはSessionEndを受領する
- **THEN** Stopをターン停止として扱い古い状態を上書きせず不明状態を明示する

### Requirement: Attention inbox
質問・権限待ち・エラーの観測は重複排除し対象sessionを特定しなければならない (SHALL)。

#### Scenario: Attention inbox boundary
- **WHEN** 同一通知を再受領する、またはsessionが終了する
- **THEN** 重複通知を出さず終了/古い待ち状態を明示し承認操作は元clientのみ

### Requirement: Context and usage provenance
Context・token・quotaは提供元、対象範囲、観測時刻、単位を区別しなければならない (SHALL)。

#### Scenario: Context and usage provenance boundary
- **WHEN** rate_limitsが存在しない、または複数sessionが同一account枠を報告する
- **THEN** Unknownを表示し共有枠を合算せず推定API費用を実請求額と区別する

### Requirement: Minimal telemetry
観測payloadの秘密・本文・ファイル内容は収集、保存、ログ、外部公開してはならない (SHALL NOT)。

#### Scenario: Minimal telemetry boundary
- **WHEN** tool inputやcredentialを含む未知フィールドが入力される
- **THEN** allowlist投影以外は破棄し通知・診断・MCPに漏らさない

### Requirement: Bounded HUD
観測キューとsession履歴には明示上限が必要であり、観測不能時は状態を劣化表示しなければならない (SHALL)。

#### Scenario: Bounded HUD boundary
- **WHEN** イベントflood、アプリ再起動、送信元切断が発生する
- **THEN** メモリ上限を守り古い状態をStale/Unknownとし未確認状態を成功表示しない
