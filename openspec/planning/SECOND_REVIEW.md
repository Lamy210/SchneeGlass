# 再レビューと修正
基準 PR #692 HEAD 054551519692588634e465fa146de071d0cdab7a。前回 OpenSpec CI成功、Bootstrap未確定。
| 指摘 | 修正 |
| --- | --- |
| P0 Agentの墓標eviction・遅延による復活 | server admission/source epoch/generation、閉じたgenerationを再登録しない |
| P0 Workspace・appearanceの二重authority | P1個別設定とP2移行を分離、field owner、旧writer排除、commit/actual区別 |
| P0 Observation/Actionのcredential流用・偽endpoint | 独立credential/peer proof/endpointと認証前budget |
| P1 Privacy Modeとlive/exportの矛盾 | scope projection、privacy中deny/approval失効 |
| P1 PoC完了・owner GO・main統合の混同 | 実行状態と判定を分離、NO-GO/INCONCLUSIVE時の依存block |
| P1 Git観測の安全性証拠不足 | positive/negative control、固定operation、アクセス/一時書込/子process/通信観測 |
| P1 SCMのhead/base/統合・失効 | 証跡key、部分結果、revocation |
| P1 受入条件が計画表と乖離 | 追加Requirement・独立scenario、全scenarioの表 |
| P1 依存・台帳の機械的検証不足 | 機械可読DAGとCI guard、候補と証跡を区別 |
| P1 全体budgetの競合 | admission・byte/count/decode・fairness・cleanup |
| P2 hooks非干渉と順序の誤解 | 独立deadline、出力/exit非干渉、順序不能時Unknown |
| P2 使用量集計と欠損 | epoch/scope/計測由来・Unknown |
未解決: 実際のtransport/peer API、Git adapter、schema ADR、全384機能の個別実装照合、各予算実測・native QAは未検証。製品実装のGOではない。

## 検証・統合の追記
- e26724f8 のCI失敗は Markdown区切り行を受入条件として誤認識したもの。3cfdff2d で厳格な行parser、正常/不正行fixture、差分診断を追加。OpenSpec Validation run 48372733821 は26変更・169シナリオ・384旧IDの整合性チェックと公式strict 27件、正常/異常fixtureに成功。
- main fa2b761d は #685 pure multi-display planner と #688 direct-child marker hints を統合済み。これらは native multi-display apply や実際の Git status を実装した証拠ではない。元の設計baseline SHAは保持し、実装開始時の照合対象へ追加。統合HEADのCIと採用レビューは別途確認。
