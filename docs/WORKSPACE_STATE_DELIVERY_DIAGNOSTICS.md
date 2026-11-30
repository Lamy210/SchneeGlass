# Workspace state delivery diagnostics

S01 / #589 の部分計測。既存のsnapshot refresh診断はread予約からstate生成・yield試行までを測るが、MainActorへの配送待ちやモデル反映を含まない。

同一のruntime sessionは1本のAsyncStreamだけを保持し、既存のbufferingNewest(1)・stop・終端state・cleanup契約を維持する。公開 start() は従来の GlassContentState を返す。Presentationのみpackage内のstartTimed()を使用し、各stateにyield直前のContinuousClock.Instantを付与する。別streamへの中継や追加Taskは作らない。

Workspace側は既存のcancel/token確認とentry存在確認を通過し、contentStateへの代入を完了した場合にのみ経過時間を記録する。seed/通常更新/終端stateを含む。上書きされたbuffer内の古いstate、失効したsession、存在しないGlassは測定対象外。時刻はstateごとに保持し、別stateの時刻を使わない。

```sh
log stream --level default --predicate 'subsystem == "io.github.lamy210.schneeglass" AND category == "workspace-state-delivery"'
```

出力例（合成値）: `state=ready elapsed_ms=1.25`。stateはloading/empty/ready/unavailable/failedの固定分類。ID、path、file名、bookmark、timestampそのもの、error詳細は出力しない。ログはローカル観測用で、共有時は人が確認した集計のみを記録する。実機のログ取得と負荷は未検証。

## 解釈の限界

これはyield直前からObservable model代入終了までのmonotonic経過時間で、初期操作、snapshot read、SwiftUIのlayout/draw、画面表示完了、ユーザー操作開始からの全体latencyではない。bufferから消えたstateは集計されず、配送成功率も証明しない。snapshot refresh時間のp95とこの値のp95を足してend-to-end p95としない。state種別や測定シナリオを区別する。S01のUI latency・24時間soak・physical footprint・数値SLOの受入は別途必要。

## 回帰テスト

既存のuntimed streamテストに加え、timed streamで複数manual refreshを順次完了させ、未消費の最新stateと対応するemission時刻の範囲、両start APIの排他、terminal replacementと終了後のaccess/watcher解放を検証する。sleepや固定ミリ秒の性能しきい値は使わない。
