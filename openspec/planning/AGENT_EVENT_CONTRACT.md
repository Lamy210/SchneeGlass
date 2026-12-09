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

## セッション識別・順序・墓標の安全条件
SessionKey = (server-assigned source, source epoch, opaque session, server-assigned session generation)。接続再開/再pairとprovider resumeは別概念。source credentialがsessionの生成権を無制限に持たないよう、観測登録の上限とserver側admissionを使う。登録がないイベントは表示せず、SessionStart/明示登録の一回限りの手順だけが生成可能。transport再送とprovider新規SessionStartを区別する。
終了・失効時に旧generationのadmissionを閉じ、旧generationをデータイベントで再登録できないようにする。墓標200件/24hは表示履歴用であってauthorityではない。履歴がevictされても旧generationを復活させない。上限を超えたら新規登録を拒否、または明示再pairでsource epoch全体を更新し全旧イベントを無効化。期限切れのframeや旧接続は拒否。server再起動で全source epoch失効、再pair必須。
sequenceを信頼できる場合のみ、同一source/stream/generation内で単調増加。Hook並行起動では送信順・受領順と実際の実行順が一致しない。correlation/順序を証明できなければ状態はLast observed/Unknownの個別観測だけ。gap/flood後は正当な再同期または新generationでのみ復帰。Status Lineは独立metrics streamでありSessionEndを打ち消さない。
Attentionは種類と相関ID（存在する場合）のみ。相関が無ければ候補表示と明示dismissだけ。dismissは承認/解決を意味しない。SessionEnd/expiryで閉じる時も状態を「終了/未確認」にする。通知から元Terminalへ移るには明示登録された検証可能なhandoffが必要。PID/タイトル/任意文字列で他アプリをフォーカスしない。導線を証明できない場合は安全なプロジェクト表示のみ。
## 非干渉の測定
100msは同期側追加待ち時間の初期上限候補、非同期hook自身の終了deadlineとは別に計測。全process groupの回収、stdin上限、stdoutを元hookへ混ぜない、stderr/exit code/既存statusline出力を変えないことをfixtureで証明。実際に許可/拒否した既存hookの結果を観測adapterで代替しない。手動設定時もmanaged policy・既存JSONの競合を確認し変更権限を付与しない。
