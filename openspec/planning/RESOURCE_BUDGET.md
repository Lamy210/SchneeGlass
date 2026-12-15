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

## Admissionと負荷劣化
表の上限は提案値であり製品gate前に固定する。新規background jobは共通schedulerの全体4枠に含める。Git 2は4枠の部分集合。既存copy/recoveryの処理枠は変更せず非必須jobが占有しない。1MiB/16KiBはencoded frame上限、decode後のobject count/depth/string/bufferを別途制限。受信前connection上限とframe deadlineを定義。キュー上限は件数とbyteの両方（Agent 256×16KiB以下のpayload、decoded/retainedは別予算）。終了墓標・dedupのevictionはauthority解除と混同しない。source/tenant別公平性、slow consumer、cancelとapp quitの資源回収を測定。SCMはpage/response/periodを個別gateで確定、hidden時は周期poll停止。Agent/SCMの過負荷はdrop/stale/partial、既存file操作は維持。目標未達なら該当featureをdisabled/縮退し他機能の安全性を緩和しない。

## Radial追加予算（初期案・未実測）
同時overlay 1、8 Ring/各8 slot/全体64参照、深さ2。hidden時にRadial固有pollなし、既存scheduler/Agent/Git/Search上限を再利用。表示p95 100ms以下（warm、hotkeyから初回描画）、選択更新p95 16.7ms以下、追加physical footprint 32MiB以下をPoC候補とする。既存idle CPU目標・S01を維持。macOS15/26実機でedge/display/sleep/100回開閉・24h soakを測定し、監視解除、FD/メモリ回収、過負荷時リストfallbackを確認。未測定値を保証しない。
