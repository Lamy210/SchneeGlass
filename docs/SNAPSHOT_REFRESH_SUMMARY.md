# S01 Snapshot refresh 集計契約

Issue #589。Snapshot refresh診断のメッセージ本文を、操作種別・結果別に集計する補助CLI。診断イベントの実装PR #638 と独立して合成fixtureを検証する。実機QA完了や性能SLO達成を意味しない。

## 入力

対象候補・単一プロセス・指定試験区間のローカルログを確認し、対象のメッセージ本文だけを抽出する。時刻、PID、メタデータ、他カテゴリ、別プロセスのログを混ぜない。raw unified logの自動抽出・形式互換性はこのツールの対象外。実機でのOSLog表示精度や抽出手順は別途検証する。整数または小数（指数表記なし、各最大12桁）へ正規化した1行1レコードのUTF-8テキストのみを入力する。

```text
trigger=manual outcome=success elapsed_ms=12.5
trigger=filesystemEvent outcome=failure elapsed_ms=30
```

上記は合成例。予定件数は別途、対象区間のレビュー済み抽出件数として記録し、入力ファイルの行数を使った自己証明としない。

```sh
python3 Scripts/summarize-snapshot-refresh.py --expected-records 2 < "$reviewed_messages"
```

1〜100000件。未知のtrigger/outcome、負数、非有限数、余分な文字、欠損/余剰行を拒否し、非0終了時はJSONなし。エラーで生入力を出さない。空のグループの統計はnullで、0msと混同しない。

## 出力・判定

8グループ（manual/filesystemEvent × success/identityMismatch/failure/discarded）ごとのcount、min、p50、p95、maxを出す。p50/p95はnearest-rank、単位ms、時間重みなし。数値の並べ替えはDecimal、JSONは数値へ変換するため表示精度に限界がある。単一サンプル・少数サンプルを性能保証に使わない。異なる候補・試験条件の結果や失敗と成功を混ぜない。

この集計はログ欠落、改変、重複、OSLogの実際の時刻精度、UI描画時間を検証しない。期待件数一致も完全性の証明ではない。生ログや個人情報は公開しない。S01の合否は [S01実機QA計画](S01_SOAK_QA.md) を参照。
