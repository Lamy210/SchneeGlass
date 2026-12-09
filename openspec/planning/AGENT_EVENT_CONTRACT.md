# Claude Code 観測イベント契約（候補、versionごとの実証必須）
公式 https://code.claude.com/docs/en/hooks / https://code.claude.com/docs/en/statusline / https://code.claude.com/docs/en/settings 。イベント名は候補、対応可否は実際のバージョン/環境fixtureで確定。未提供イベントはUnsupported。raw hooks/Status Line JSONを保存しない。Adapterが元データから許可された数値・enum・opaque IDのみを抽出して送る。prompt/tool input/output/transcript/credential/env/絶対path/任意messageは受信前に除去。未知fieldや自由文字列を診断へ出さない。
| Event候補 | 状態の意味 | 解除/注意 |
| --- | --- | --- |
| SessionStart | Observed | 新generation、resumeは明示識別 |
| UserPromptSubmit | Turn observed | task完了ではない |
| PreToolUse / PostToolUse / PostToolUseFailure | Tool event observed | 並行toolはcorrelationがある時だけ結合 |
| PermissionRequest | Attention候補 | 全権限要求を網羅しない。解決証拠なしなら未確認 |
| Notification | 種別allowlistのみ | 質問・待ち候補、自由本文なし |
| Stop | Turn stopped | session/task終了ではない |
| StopFailure | 障害候補 | version対応確認 |
| PreCompact / PostCompact | Compact開始/完了観測 | 対応ID不明時は別観測 |
| SubagentStart / SubagentStop | 子agent観測 | Team/担当の完全把握は後続 |
| SessionEnd | Ended | 同generationの遅延イベントで復活不可 |
| Status Line | metrics snapshot | 状態/heartbeatの代用にしない |
| 無通信 | Last observed / Unknown | heartbeat契約がある場合だけtimeoutでStale |

Envelope v1候補: source_id（認証sessionから割当）、instance_generation（server発行または認証済み接続との対応）、opaque session_id、event_id、sequence（単調・source instance内）、event_kind、provider_version、observed_at、optional allowlist metrics。受領時のmonotonic clockはserverが付与。timestampだけで順序を決めない。sequence gapは欠落として状態を不明化、duplicateはbounded dedup、逆転は状態を戻さない。並行hook processにグローバルsequenceがなければ順序保証を主張しない。信頼できるsequence付与方法が未確定ならPoCで評価、できなければ単発のLast observedのみ。session再開は新generation、終了墓標の寿命とdedup上限はRESOURCE_BUDGET。statuslineとhookのsource identity対応は明示登録。cwdの自動探索なし、Worktreeはユーザー明示割当。

送信adapterは同期元処理に依存させない。独立deadline（初期100ms目標、実測で確定）、有界入力/出力・子process、失敗時drop、無制限retry/永続spoolなし。permissionDecision、追加context、hook stdoutへの観測出力を返さない。既存設定を自動変更しない。導入は差分の明示提示と手動設定、解除は自分の追加分のみ、競合時は手動。Status Lineは既存出力を維持できることを確認してから合成。未起動、クラッシュ、拒否、flood、timeout、既存hook allow/deny、stdout、解除、managed policyをfixtureで検証。非干渉を証明できなければNO-GO。実利用の認証情報・transcriptは禁止。
