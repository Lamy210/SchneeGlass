# 脅威モデル・認証境界（提案）
| 境界/脅威 | 対策・証拠 |
| --- | --- |
| 同一UID別process・PID再利用・偽session | OS由来peer identityと署名/実行identityの検証可能性、明示native pairing。UID/PID/UUIDのみ不可 |
| Credential窃取・channel混同 | observation/action別audience・scope・発行元・generation、別credential。外部Claude account credentialは取得禁止 |
| 再接続・replay | 短命session、challenge/nonceまたはOS認証、接続ごと再認証、旧session無効 |
| 失効競合 | server-owned grant、revokeとcommitを同一serialized ownerで順序付け、commit前失効で拒否 |
| frame flood/巨大入力 | 認証前後budget、frame/queue/timeout、拒否、GC、子process回収 |
| untrusted Git/config | GIT_READONLY_CONTRACTの隔離PoC |
| prompt/通知への秘密混入 | source側allowlist、文字列長・制御文字・未定義field拒否、UI mask、本文保存なし |
| SCM token漏洩 | host/audience固定、Keychain、redirect拒否、権限最小、revoke |
| TOCTOU | root/identity/revision/topologyを実行直前検証、approval exact bind |
認証方式は未選定。XPC/Unix socket等を署名Sandboxで比較、NO-GOなら手動import/clipboard/offline。credentialの生成・保管・失効・再pair・再起動は採用ADRで確定。初期は永続pairingなし、app再起動で全session/grant無効、再pair必須を提案。pairing秘密は十分なCSPRNG、期限付き一回限り、比較は安全な手法、平文ログ禁止。秘密の配布経路を証明できなければ不採用。同一ユーザーの完全な敵対プロセスを無条件に防げるとは主張しない。観測送信元が認証されても内容の真実性や実行権限を保証しない。各PoCのowner承認前はsyntheticのみ。

## 採用ゲートと通信の所有者
観測と操作は独立のOS peer proof、pairing UI、credential store、audience、session、endpointを持つ。transport実装のコード再利用は許すが、認証・grant・request dispatchは共有しない。操作grant発行はtrusted native UIのみ。登録・失効UIを持ち、失効時は同一serialized ownerでadmissionとapprovalを閉じる。認証前にもconnection/bytes/time budgetを設定。秘密を送る前に接続先identityを検証し、未検証のendpointにcredentialを送信しない。secretをargv/env/ログ/共有ファイルに置く方式は不採用。peer proofとsecretの配布・保持が証明不能ならNO-GO。フレームparseはサイズ確認後、未知version/typeはreject。IPC request IDはcorrelationのみでauthorityではない。
本番のacceptanceはPoCの組合せごと（OS、署名/配布方式、transport、client、entitlements）に限定。無署名開発環境の成功をad-hoc公開版の証明に流用しない。検証対象外はUnsupported。

## Radial Launcher追加境界
誤起動（dead zone・明示確定・one-shot）、stale selection（session/revision/対象再検証）、偽descriptor（Action ID allowlist、未知field拒否）、Privacy遷移（選択失効・projection）、focus/画面切断（cancel）、overlayの入力漏れ（既存shortcut・local eventのみ）、未知handoff（retry禁止）を検証。第三者pluginや任意commandは製品対象外。
