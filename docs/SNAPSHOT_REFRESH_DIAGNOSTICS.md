# S01 Snapshot refresh ローカル診断

Issue #589 のUI応答計測に向けた段階的な診断。対象候補を起動する前に以下を開始する。

```sh
log stream --level default --predicate 'subsystem == "io.github.lamy210.schneeglass" AND category == "snapshot-refresh"'
```

GlassRuntimeSessionがsnapshot readを予約した後からstate生成・streamへのyield試行が終わるまでをContinuousClockで測定し、1 readにつき1件の `trigger`, `outcome`, `elapsed_ms` を記録する。

- trigger: manual / filesystemEvent。
- outcome: success（snapshot取得・state生成）、identityMismatch（置換検出）、failure（既存の列挙失敗状態）、discarded（停止中に戻った結果を破棄）。
- 初期seed、coalesced manual request、他readの終了待ち、FSEventsの配信待ち、停止処理、UIによるstream消費・描画時間は含まない。
- successは画面反映・stream受信の証明ではない。bufferingNewestによる中間状態の消失があり得る。p50/p95を算出する際はtrigger/outcome別に分ける。実操作から画面表示までのUI latencyは未計測。

固定カテゴリ、列挙値、数値のみ。ファイル名、パス、ID、bookmarkはログ本文に含めない。OSログの欠落・別プロセス混在・測定overheadに注意し、生ログは公開しない。ネットワーク・追加権限なし。実機ログ取得と性能SLOは未検証。[S01実機QA計画](S01_SOAK_QA.md) の合否を置き換えない。

集計手順は [Snapshot refresh 集計契約](SNAPSHOT_REFRESH_SUMMARY.md) を参照。NDJSON補助モードは実機形式の確認後に利用する。
