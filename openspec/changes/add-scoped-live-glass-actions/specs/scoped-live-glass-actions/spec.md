## ADDED Requirements

### Requirement: Discover actual capabilities
Action Catalogは実装・検証済みのactionとscope/availability/side-effectのみを公開しなければならない (SHALL)。

#### Scenario: Discover actual capabilities boundary
- **WHEN** 未承認transportまたは未実装appearance actionがある
- **THEN** live actionを広告せずoffline計画のみ提供する

### Requirement: Authenticated local session
live clientは認証済みpeerと明示native pairing・server-held grantを必要とする (SHALL)。

#### Scenario: Authenticated local session boundary
- **WHEN** 同一UIDの未pair client、偽造UUID、または観測eventを送信する
- **THEN** 認証・操作を拒否し他の権限を引き継がない

### Requirement: Exact approval
layout applyは30秒以内の一回限りのnative approvalとexact stateの再検証を必要とする (SHALL)。

#### Scenario: Exact approval boundary
- **WHEN** replay、期限切れ、scope変更、human dragまたは画面切断が発生する
- **THEN** 書き込みなしで拒否し再計画を求める

### Requirement: Commit and read back
applyは既存serialized mutation gateとCASを経由し結果を実際に読み戻さなければならない (SHALL)。

#### Scenario: Commit and read back boundary
- **WHEN** 永続化または一部OS更新が失敗する
- **THEN** partial/unknownを返し成功扱い・無断retryをしない

### Requirement: Bounded protocol
IPCは有界frame・同時数・timeout、version negotiation、typed errorを提供しなければならない (SHALL)。

#### Scenario: Bounded protocol boundary
- **WHEN** oversized frame、切断、revoke、未知methodが発生する
- **THEN** 拒否しリソースを解放して関連approvalを失効する

### Requirement: No ambient authority
外部AIは許可対象外Glass、raw path、Bookmark、user-owned source、任意processを操作してはならない (SHALL NOT)。

#### Scenario: No ambient authority boundary
- **WHEN** clientが未許可IDやshell文字列を要求する
- **THEN** 拒否しログに秘密を残さず既存ファイルを変更しない

### Requirement: Gated action expansion
appearance/Workspace actionはlayout gate成功と各機能のnative validation後のみ追加しなければならない (SHALL)。

#### Scenario: Gated action expansion boundary
- **WHEN** 未対応OS、busy/recovery、未承認componentを含むplanが要求される
- **THEN** advertiseまたはapplyを拒否し既存設定を維持する
