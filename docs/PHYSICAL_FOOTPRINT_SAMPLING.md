# S01 Physical Footprint の独立計測（実機未検証）

Issue #589。RSS (ps) とは別に、macOS SDKの公開 `proc_pid_rusage` / `RUSAGE_INFO_V0` / `ri_phys_footprint` を使うローカル補助CLI。Appleの[WWDC22解説](https://developer.apple.com/videos/play/wwdc2022/10106/)を根拠とする。アプリへの組込み、privileged task port、sudo、追加entitlement、ネットワーク、telemetryは不要。外部PIDの取得許可は実機で確認し、失敗時に権限を緩和しない。

## 実行

exact-main候補を通常起動し、対象PIDを人が確認する。Xcode/Command Line ToolsのmacOS SDKを使う。新規ローカル一時ディレクトリにのみ出力する。

```sh
work="$(mktemp -d "${TMPDIR:-/tmp}/schneeglass-footprint.XXXXXX")" || exit 1
xcrun clang -std=c11 -Wall -Wextra -Werror Scripts/sample-physical-footprint.c -o "$work/probe" || exit 1
"$work/probe" --pid 12345 --interval 60 --samples 1441 > "$work/footprint.csv"
```

引数順は固定。PIDは実際の値、間隔5〜3600秒、件数1〜10000。最初の観測は直ちに行い、以後は観測終了後に指定秒数待機する。catch-upは行わないため総時間は延び得る。elapsedはmonotonic clockの観測完了時点。睡眠復帰、欠損、測定overhead、実際の観測spanは別途確認する。

CSVは sample,elapsed_seconds,physical_footprint_bytes の3列。指定PIDの起動時刻と実行ファイルpathを観測前後・観測間で照合し、basenameがSchneeGlass以外、終了、読取失敗、不一致で非0終了する。pathやPIDは内部比較にだけ使い出力しない。PID/起動時刻/path照合は真正性や全raceの不存在、同じpathのexecを完全に証明しない。対象の候補SHA・digest・プロセス・操作条件は人が独立確認する。

終了コード0と正確なサンプル数・観測時間を確認する。不完全CSVを成功として集計しない。raw CSVは公開しない。既存CPU/RSS/FD CSVのschemaを変えず、別runとして計測する。両計測の時刻原点は独立しており同一瞬間の値と扱わない。実機SLO・24時間測定は未完了。

## 検証

Canonical CIで同一SDKからprobeと使い捨ての子プロセスをコンパイルし、正のfootprint、別実行ファイル拒否、不正引数、対象終了後の観測停止を検証する。実際のSchneeGlass候補やmacOS 15/26での長時間計測・sleep/wake・測定overheadの証明ではない。S01合否は既存[S01実機QA計画](S01_SOAK_QA.md)を参照。

## 集計

probeが終了コード0で完了したことを確認してから、別途決めた期待件数・間隔・必要観測秒数で集計する。以下は24時間試験の例。

```sh
python3 Scripts/summarize-physical-footprint.py --expected-samples 1441 --interval 60 --minimum-observed-seconds 86400 < "$work/footprint.csv"
```

短いsmokeでは必要秒数0を明示できるが、本soakの短縮承認に使わない。header、連番、完全な行、単調elapsed、uint64範囲、件数、丸め前の観測spanを検証する。異常時は非0終了、JSONなし。最大観測gapと指定待機時間の2倍超のgap件数は診断値であり、sleep/wakeや欠落の証明ではない。

出力は整数bytesのmin/p50/p95/maxと先頭・末尾の非重複20%窓のp50および差。p50/p95はnearest rank（偶数件の平均medianではない）。既存RSS/FD集計のmedianと混同しない。bytesは整数を維持するが、JSON consumer側の数値精度にも注意する。サンプル1件では窓差とgapはnull。集計だけでは終了状態・source/digest・真正性・同一プロセス・リーク・SLOを証明しない。実機の証跡はS01の正本に従う。
