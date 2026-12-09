# 共通リソース予算（初期案）
実測前の値。global budgetをowner reviewで確定し、各変更が独自に上限を増やさない。
| 項目 | 初期案 |
| --- | --- |
| 既存Folder | 直下500件/Glass、既存copy/recovery優先 |
| Agent | 64 active sessions、16KiB frame、queue256、履歴/墓標各200、24h最大保持、heartbeat契約時のみ120s stale |
| Git | 32 repo、64 worktree合計、1MiB output、2s timeout、同時2 |
| Live | frame最大1MiB、全体同時8 request/4 sessionをPoC候補、承認32/30s既存 |
| Shelf/Note | 32参照/棚、全体256参照、Note 16KiB/件、全体1MiB初期案 |
| Smart | AST depth8/node64、文字列256byte、既存snapshot範囲 |
| 共通 | background job全体4、非必須jobはdrop/coalesce、copy/recoveryを飢餓にしない |
測定: 実機macOS15/26、hardware/OS/build SHA、1/4/8/16 Glass、0/16/64 Agent、1/4/16 repo、最大複合負荷と24h soak、sleep/wake/display disconnect。warmup後5秒サンプル、idle平均CPU（1core=100%）、RSS/physical footprint別、FD/scope、p95 event-to-visible/switch、dropped/stale数、energy。初期目標 idle CPU <1%、4 Glass RSS<=200MB、16<=400MB、Agent追加<=32MB、event p95<=250ms（正常負荷、dropは別計測）、Workspace p95<=500ms、crash/原本消失0。未計測のためSLOではない。過負荷時は非必須更新抑制、cache解放、Unknown/Partialと手動更新。上限逸脱時は新機能を無効にする。既存S01条件は変更しない。
