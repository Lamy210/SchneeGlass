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
