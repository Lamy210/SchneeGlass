# S01 Security Scope ローカル診断

Issue #589 の計測補助。実機QA完了を意味しない。

対象候補を起動する前に、Terminalで以下のローカルログを取得する。

```sh
log stream --level default --predicate 'subsystem == "io.github.lamy210.schneeglass" AND category == "security-scope-lifecycle"'
```

SecurityScopedAccessCoordinatorの初期化時に `scope_balance=0`、成功したstartAccessingの復帰後に+1、対応するstopAccessingの復帰後に-1を報告する。ハンドル登録前の暫定取得、キャンセル、identity不一致、bookmark refresh失敗を含む。重複releaseや開始拒否は残高を変えない。

この値は当該coordinatorの完了済みstart成功数−完了済みstop数。actor reentrancyにより処理中の呼出しは復帰まで反映されない。OS内部のアクセス権限総数、他のscope利用経路、File Safetyの完全性を証明しない。releaseAllは既存の登録済みハンドルを解放する操作であって、進行中のacquireを停止する操作ではない。安定状態および終了前に既存shutdownのquiescence後の残高を確認する。

固定カテゴリと整数だけをログ本文に記録する。パス、URL、ID、bookmark、ファイル名は記録しない。ネットワーク送信・新規権限・定期pollingなし。OSログ自体には時刻やプロセスなどのメタデータが含まれ得るため、raw logは公開せずレビュー済み集計のみ共有する。

使い捨てfolderで複数Glassの作成、再接続、失敗・キャンセル、閉開、終了を検証する。欠落、途中起動、プロセス混在があれば完全な証跡と扱わない。実機ログ取得は未検証。S01の合否は [S01_SOAK_QA.md](S01_SOAK_QA.md) を参照。
