# 操作権限
| 操作 | GUI | Offline CLI/MCP | Observation | Live Action初期 |
| --- | --- | --- | --- | --- |
| 既存Folder閲覧/安全Copy | 既存契約 | 非公開 | 不可 | 不可 |
| 配置計画 | 既存 | 既存offline | 不可 | scope read/preview |
| 配置適用 | 明示 | clipboardのみ | 不可 | native承認+再検証 |
| 外観/Workspace変更 | GUI検証後 | 非公開 | 不可 | 後続 |
| Agentイベント受信 | opt-in設定 | 非公開 | 専用受信 | 不可 |
| Git/SCM情報 | 各GO後 | 非公開 | 不可 | 不可 |
| 原本変更/任意shell/承認代行 | 禁止 | 禁止 | 禁止 | 禁止 |
観測と操作のcredential/audience/session/endpointを分離、共通UIDを権限にしない。Action Catalogは実装・検証済みcapabilityのみ。ADR-0013: server-held exact session/scope/before/after/revision/topology、30秒未満、最大32、one-shot。消費は成功を意味しない。serialized ownerでcommit直前に再検証、失効との順序を明確化、commit後の取消は結果を確認して補償を別承認。unknown outcomeの自動retry禁止。権限・対象・失効をユーザーが確認できるUIを必須とする。

## Privacy・scope・結果
Privacy Modeは画面表示のみでは不十分。自アプリの検索・VoiceOver・通知・preview・live snapshot/export等の対象fieldをmask/denyする共通projectionを利用する。すでに外部へ送った情報や外部アプリの画面を消去できるとは主張しない。初期Live layoutは対象ID、frame、lock、revision、topology、必要なavailabilityのみ（名称/path/Note/Git/Agent情報なし）。Privacy Mode中の新規外部read/exportとapplyは初期仕様で拒否、未消費approvalを失効。既存offline計画はユーザーが自ら提供したsnapshotだけ。
Apply結果: rejected（commitなし）、committed_and_verified（actual一致）、committed_degraded（確定desiredあり、actual不一致）、unknown（確定可否不明）。承認消費/受領成功はcommit成功ではない。retryは新しい計画・新規承認が必要。すでにcommit境界を越えた要求は取り消しと成功を混同しない。

## Radial Launcher
RadialはGUI内の選択surfaceのみ。既存handoff/Workspace/検索/観測Use Caseと同一認可。hover・方向選択・外部観測イベントは実行権限ではない。新規CLI/MCP/live actionは追加しない。Privacy projectionと失効を既存契約に従わせ、任意shell・外部window操作・自動承認・原本変更を許可しない。
