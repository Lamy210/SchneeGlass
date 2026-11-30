# S01 Workspace state delivery 集計契約

Issue #589。PR #645で統合したworkspace-state-delivery診断メッセージを扱う独立した補助CLI（#646で統合）。macOS CIの合成fixtureは成功したが、実機ログ互換性は未確認。既存Snapshot refresh集計と入力・出力を混同しない。

## 入力

対象候補、単一プロセス、試験区間を人が確認したローカルログから、対象カテゴリのメッセージ本文のみを抽出する。整数または小数（指数表記なし、各最大12桁）に正規化し、UTF-8の1行1レコードとして渡す。次は合成例。

```text
state=ready elapsed_ms=1.25
state=empty elapsed_ms=0.5
```

```sh
python3 Scripts/summarize-workspace-state-delivery.py --expected-records 2 < "$reviewed_messages"
```

1〜100000件。未知state、負数、非有限数、余分な文字、欠損/余剰行、改行のない未完行を拒否する。生ログやNDJSONは入力しない。件数は独立したレビュー済み抽出件数と照合し、入力行数の自己証明としない。非0終了時はJSONなし、生入力はエラーへ出力しない。

## 出力と限界

loading/empty/ready/unavailable/failedの5グループのcount/min/p50/p95/max（ms）。Decimalでソートしnearest-rankで計算。JSON数値への変換で精度に限界がある。空グループの統計はnull（0msではない）。

測定対象はstate配送からモデル代入までで、描画、全操作時間、バッファで上書きされたstateを含まない。異なる候補、シナリオ、プロセス、stateを混ぜない。Snapshot refreshのp95との単純加算はend-to-end p95を証明しない。ログの真正性・欠落・重複・対象PID・時刻はCLIから証明できない。rawログを公開しない。実機形式確認・SLO策定・実機QAは別途必要。
