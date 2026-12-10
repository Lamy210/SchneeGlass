# 部分実装・統合証跡
確認基準 main d4d3d7e545ec3f6f88bf170a210e7d23635c54f2。この表は確認済みのPR・CIの証跡索引であり、全scenarioの合格・正式公開・ADR採用の証明ではない。以下は今回読み戻した範囲。確認後のmain変更には新しいCIが必要。

| 対象 | 統合commit / PR | 検証済み範囲 | 残存条件 |
| --- | --- | --- | --- |
| 複数画面配置 | 232feb0341bc4598248d36987bc265ff1cc74a5d / #685 | pure planner、PR Bootstrap 48043273066 | native apply、topology・復元・QA |
| Developer識別 | fa2b761d2ed1058d9b0ae96f618f42a920883567 / #688 | marker・PR Bootstrap 48043236333 | Git CLI/libgit2の観測は未実装 |
| OpenSpec導入 | 2277e0fe7289fb361fb2529634b3df2175e70c1f / #692 | PR Strict 48373662295、Bootstrap 48373662310、main統合後Strict 48455064897 | 384項目の個別照合、全scenario証跡、管理者の必須check設定 |
| Shelf基盤 | 423b2650a26836cafd611903509f845ba239b8f0 / #691 | pure reference model、PR Bootstrap 48373581281、統合main Bootstrap 48455064981 | 型付きschema、UI、live identity/Scope再検証、native QA |
| Live IPC提案 | ae342e7cf9d11ea72fc06140a7051ce9e198cd14 / #689 | Proposed文書、PR Bootstrap 48455272756、Strict 48455272765 | transport選定・signed PoC・owner GO・本実装なし |
| Typed Glass提案 | d4d3d7e545ec3f6f88bf170a210e7d23635c54f2 / #690 | Proposed文書、PR Bootstrap 48455291017、Strict 48455291056 | authority/旧writer排除・ADR採用・native実装なし |

直前のmain 423b2650 では Bootstrap 48455064981、CodeQL 48455065026、OpenSpec 48455064897 が成功。main d4d3d7e5 の統合後Bootstrap 48465988087 と OpenSpec 48465988135 は成功（2026-12-10再確認）。CodeQLはこのHEADの実行結果なし。

## 保留する機能
- #683 Fit/Fill、#684名前付き表示プロファイル: 最新の確認時点でPR CI成功。native acceptanceはNOT RUN。#687 presetもBootstrap 48455412174・Strict 48455412146・Candidate 48455412145 成功、native acceptanceはNOT RUN。表示プロファイルは名前とvisibility membershipだけで、名前付きWorkspaceの永続化とは異なる。
- #679 PTY双方向raw modeは既存NO-GO。#547は #519のガバナンス証明とowner判断が必要。#520のexact-main候補・人手QA・承認なしに公開しない。
- 新しいGit/Agent/IPCのPoCは未実行。技術方式・本番権限を決めない。
- ACCEPTANCE_MATRIXの製品scenarioは未実行のまま。ここでCI証跡を追加したことをもって合格・Archiveしない。
