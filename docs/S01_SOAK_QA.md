# S01 実機QA計画

Status: Proposed — 試験未実施・SLO未承認。Issue #589 と v1.0ロードマップのS01測定条件を統一する。実機の利用可否・最終的な試験範囲は所有者が確認する。

## 1. 試験条件

| シナリオ | Glass数 | 観測間隔 | 予定サンプル数 | 条件 |
| --- | --- | --- | --- | --- |
| idle baseline | 1 / 4 / 8 / 16 各別run | 5秒 | 361 | 60秒warmup後30分、外部変更なし |
| burst | 1 / 4 / 8 / 16 各別run | 5秒 | 121 | 10分、使い捨てfolderのみ |
| 予備soak | 8 | 60秒 | 481 | 8時間 |
| 本soak | 16 | 60秒 | 1441 | 24時間 |
| lifecycle / reconnect | 4 / 16 | 5秒 | 実施時間に応じて事前決定 | 8回の閉開・再接続、停止対象の残存確認 |
| sleep/wake | 4 / 16 | 60秒 | 実施時間に応じて事前決定 | 10回、復帰後の内容・監視・操作確認 |
| 外部volume / display | 4 / 16 | 5秒 | 実施時間に応じて事前決定 | 切断、復帰、対象同一性、画面到達性 |

各Glassのfolder fixtureは0/500/501 regular filesを含む。短時間baselineでは件数条件を別runで測定し、soakでは混合fixtureの内訳を記録する。macOS 15/26ごとに対応する実機、CPU architecture、OS buildを確認し、未確保組合せはBLOCKEDと記録する。予備soakは本soakを代替しない。

### 使い捨てフォルダの準備

`python3 Scripts/create-soak-fixtures.py --glasses 16 --profile mixed` で、新規のOS一時ディレクトリに各Glass用の合成folderを作成する。短時間baselineは `--profile empty` / `500` / `501` を別々に指定し、Glass数は1/4/8/16。mixedは4/8/16で0→500→501件の順を繰り返す。16 Glassでは5組＋空folder1個となる。生成結果のJSONのrootと各folder名をローカルで確認し、アプリから手動で選択する。

既存folderを入力する引数はなく、毎回新しいprivate temporary rootを作る。ファイルは固定名・合成内容のみ、排他的createで上書きしない。途中失敗時は非0終了・成功JSONなしで止まり、部分生成物を自動削除しない。rootを含むJSONはローカル専用とし公開証跡にはfolder件数・profileのみを転記する。一時rootの寿命はOSに依存するため長時間試験前に確認する。アプリの設定・bookmark・実データ・権限は変更しない。

### 合成ファイルの事前・事後検証

生成直後と試験終了後、書き込み・copy・burst等が停止している状態で、同じroot・事前に決めたGlass数・profileを指定する。

`python3 Scripts/verify-soak-fixtures.py --root "$fixture_root" --glasses 16 --profile mixed`

生成された固定名・固定内容と独立に照合する。rootおよび各folderはprivate mode 0700・実行user所有を要求し、指定rootの最終要素とその配下をsymlinkとして開かない。directory fdを基準にし、予期しない名前、欠損、余剰（.DS_Store含む）、非regular file、hardlink、内容違い、観測中の一部metadata変更を拒否する。大きなファイルはsizeで拒否し、読み取りも期待長+1 byteに制限する。書き込み・削除・修復は行わず、失敗時は非0終了・成功JSONなし。成功JSONにはroot/path/filenameを含めず、profile・Glass数・総件数・期待状態との一致のみを出力する。

実ユーザーのfolderは指定しない。prefixやmodeの検査はrootの真正性を証明せず、親パスのsymlinkや全raceを排除しない。読取によるatime等のOS側metadata変化はあり得る。これは静止時点の合成ファイル名・内容・一部属性の照合であって、事前事後のinode同一性、試験中の一時的変更後の復元、全metadata、コピー先の完全性、全File Safetyを証明しない。burstで意図した変更を加える場合は操作の記録と期待する最終状態を別途確認し、本来のfixtureと一致させるための自動削除・修復は行わない。失敗原因（アプリ、OS、試験操作、観測失敗）を人が調査し、成功扱いしない。実機QA・性能SLOは従来どおり別途必要。

予定サンプル数は「予定秒数 ÷ 観測間隔 + 1」。既存CLIは5〜3600秒・1〜10000 samplesのみ対応する。1秒のps/lsof観測は要求しない。実経過時間・計測間隔の欠損は集計で別途確認し、サンプル数だけで所定時間の観測を証明しない。過度な遅延や計測負荷は記録してレビューし、睡眠による観測欠損を正常なidleデータと混ぜない。プロセス再起動時は新runに分ける。

## 2. 証跡

- exact candidate source SHA、Actions run/artifact ID、内側ZIP SHA-256、version/build、OS build、CPU architecture、RAM、表示環境、言語。
- fixture種別と件数、Glass数、各操作の回数・開始終了、計測条件、予定/実サンプル数、実経過時間、最大観測gap、計測プロセスの終了状態。
- CPU/RSS/FDのmin/median/p95/maxと前後窓差分。Physical Footprintは別runの整数bytesのmin/p50/p95/max・前後窓p50差（nearest-rank）として記録する。両runの開始時刻・終了状態・実観測span・gap・負荷条件を別々に記録し、同時刻の値や同じmedian定義とみなさない。観測間隔の欠損および測定overheadを区別する。
- Watcher登録数、Security Scope残高、Snapshot readとWorkspace state deliveryの各部分時間、Physical Footprintはps/lsofサンプラーの対象外。下記の独立計測方法を使用する。未計測ならNOT RUNまたはBLOCKED。UI latencyは操作開始から最終表示反映までのmonotonic elapsedとし、操作種別を混合しない。部分計測をUI latencyの代替にしない。
- crash/hang、復旧結果、ファイルの原本非変更、意図しない上書き/削除の有無、未解決リスク。使い捨てfixtureの事前/事後状態を比較する。

公開証跡に絶対path、実ファイル名、raw bookmark、PID、raw CSVを含めない。ローカル計測は [LOCAL_RESOURCE_SAMPLING.md](LOCAL_RESOURCE_SAMPLING.md) の既存ツールを使用する。

### Watcher lifecycleのローカル診断

対象候補を起動する前にmacOSのTerminalで以下を開始する。実機でログ形式と取得可否を確認する。

```sh
log stream --level default --predicate 'subsystem == "io.github.lamy210.schneeglass" AND category == "watcher-lifecycle"'
```

初期化時の0、監視登録成功後、native stop/invalidate/releaseとstream finish後の `active_watchers` 件数だけを出力する。イベント受信ごとのログや定期polling、ファイル名・path・ID・bookmarkの出力は行わない。duplicate stopは件数の変化を報告しない。監視の登録/解放数はFileEventHubが管理する登録済みセッション数であって、OS内部の実リソース全数やsecurity scope数ではない。既知の使い捨てGlassを順次開閉して件数変化と0への復帰を照合する。ログ欠落・途中起動・別プロセス混入は完全な証跡として扱わない。raw logは公開せず人が確認した集計のみを記録する。実機ログ取得は未検証。

### その他のローカル診断

- [Security Scope](SECURITY_SCOPE_DIAGNOSTICS.md): coordinatorの完了start/stop残高。
- [Snapshot refresh](SNAPSHOT_REFRESH_DIAGNOSTICS.md): read予約後からstate生成・yield試行までの処理時間。UI描画時間は含まない。
- [Workspace state delivery](WORKSPACE_STATE_DELIVERY_DIAGNOSTICS.md): stateのyield直前からMainActor上でのWorkspace Model反映完了まで。実描画・操作全体の時間は含まない。
- [Snapshot refresh集計](SNAPSHOT_REFRESH_SUMMARY.md) / [Workspace state delivery集計](WORKSPACE_STATE_DELIVERY_SUMMARY.md): 別カテゴリごとに独立した入力・集計を使用する。
- [Physical Footprint計測・集計](PHYSICAL_FOOTPRINT_SAMPLING.md): macOS SDKのread-only probe。既存ps/lsofとは別runで同じシナリオを再現する。

各ログは実機で取得・確認する。これらの部分計測だけではUI latencyやOS内部のリソース総数、S01の合否を証明しない。

### 固定時間シナリオの実行と証跡照合

下表は各runで独立して設定する値。各サンプラーの正常終了を先に確認し、集計器に同じ予定件数・間隔・最低観測秒数を明示する。観測開始から終了までの実際のspanはサンプラーごとに異なり、予定件数だけでは時間を満たしたことにならない。

| run | interval / wait (秒) | expected samples | minimum observed seconds |
| --- | ---: | ---: | ---: |
| idle baseline（warmup後） | 5 | 361 | 1800 |
| burst | 5 | 121 | 600 |
| 予備soak | 60 | 481 | 28800 |
| 本soak | 60 | 1441 | 86400 |

CPU/RSS/FDの集計: `python3 Scripts/summarize-process-resources.py --expected-samples 1441 --interval 60 --minimum-observed-seconds 86400 < "$resource_csv"`。Physical Footprintは別runで `python3 Scripts/summarize-physical-footprint.py --expected-samples 1441 --interval 60 --minimum-observed-seconds 86400 < "$footprint_csv"`。これは本soakの例であり、別シナリオは表の値に置換する。lifecycle等の可変時間シナリオは操作数・待機・予定件数・最低観測秒数を事前記録する。

- resource samplerは観測開始に次回をanchorし、footprint probeは観測完了後に待つ。時刻原点・観測overheadが異なるため値の時系列をjoinしない。同一候補、同一OS/build、同一fixture、同一Glass数、同等の操作負荷を記録して比較する。
- 不足時間、非0終了、余剰/欠損行、対象終了・変更はそのrunをBLOCKEDとする。最低観測時間を引き下げて本試験をPASSとしない。観測負荷やgapの原因を調べ、条件を変える場合は明示し新runを行う。
- ログは対象プロセス・試験区間・カテゴリを人が独立して確認する。SnapshotとWorkspaceの集計件数・p95は別々に記録し、p95の加算によるUI end-to-end推定をしない。bufferで失われたstateや欠落ログの数はこれらの集計から証明できない。
- 実UI latencyは実機上で操作・観測方法・表示完了の定義を事前に合意し、同一条件で観測する。未定義・未測定ならBLOCKED。実描画・長時間耐久性・数値予算の承認はCI fixture成功とは別。
- 公開するのは確認者、候補識別子、条件、集計、PASS/FAIL/BLOCKED/NOT RUN、理由と残リスクのみ。raw CSV、raw unified log、PID、path、bookmarkは公開しない。

## 3. 合否

- FAIL: crash/hang、意図しないmutation、原本喪失、権限逸脱、誤ったfolder identity、復旧不能、確認された監視/アクセス解放不均衡。
- BLOCKED: 実機/計測手段/候補不足、必要証跡の欠落、失敗した計測、判定基準未確定。未実施はPASSとしない。
- PASS: 全必須シナリオで操作結果・安全性・証跡を確認し、レビュー済み数値予算内であること。数値予算確定前の正常な計測はbaseline取得としてのみ記録する。
- idle CPU中央値1%以下は仮説。RSS/FD/latency/physical footprintの予算は比較可能な実測を得てレビュー後に決定する。RSS/FD差だけでリークを断定しない。
- 500-item snapshotの既存CI ceiling（worst 0.5秒未満）は維持し、実機SLOに転用しない。

本計画はS01の受入条件を緩和せず、実機QA完了、#589 close、#520 owner QA承認、正式公開を意味しない。
