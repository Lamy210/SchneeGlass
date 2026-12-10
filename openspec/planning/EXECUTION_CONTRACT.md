# 並行実装・統合契約
## 開始時
各担当は最新main SHA・PR状態・依存証跡・変更ID・対象ファイル・競合レーン・採用ADRを記録し、1変更/1責務のWorktreeとbranchを用意する。既存PR #683/#684/#685/#687/#688/#689/#690/#691 の差分を確認し、同じ機能の再実装を避ける。#519/#547/#520/#561/#589 の公開条件は既存管理者の判断を待つ。未マージPRや手元の変更を上書きしない。
## 状態と判断
| 状態 | 次に進む条件 |
| --- | --- |
| Proposed | specレビュー、依存・範囲・受入条件が明確 |
| Ready | 必須依存完了、必要なowner承認、担当/branch確定 |
| In progress | 個別テストと差分レビュー |
| Blocked | 未承認/NO-GO/競合/検証不能、理由とfallback |
| Verified | exact-head CI＋該当native QA＋scenario証跡、review |
| Integrated | mainに検証済み内容が統合、統合後CIを確認 |
| Archived | 適用済みdeltaのmain specと実装を照合、未実装を含まない |
| Withdrawn | ownerレビューで中止理由・後続先を記録。main specへ適用しない |
PoCはGO/NO-GO/INCONCLUSIVEを判定する変更。結果に応じて該当scenarioを実行し、実験不能の条件は証拠付きN/Aにする（成功扱いにしない）。証拠・残余リスク・代替・owner決定があれば結果レポートの変更は完了できる。NO-GO/INCONCLUSIVEでは依存本実装がBlockedのまま。PoCのアーカイブは評価手順の履歴だけであり、製品capabilityやGO証跡とは別。
## 証跡
1 scenarioごとに test/fixture path、run URL、対象SHA、OS/toolchain、expected/actual、PASS/FAIL/NOT RUN/N/Aと理由、reviewerを記録。N/Aはowner承認された非対象に限定し必須gateのskipには使わない。機能IDのImplementedは採用済みspecと実装箇所と試験証跡が揃ったときのみ。旧台帳の候補はその根拠にしない。
## 統合
mainの変化ごとにbase/head/差分・競合を再評価。共有schema/coordinator/localization/entitlementsは担当を一つにし、別laneが同時に変更しない。変更先とのmerge後に再度CI、失敗/Unknownはマージ可とみなさない。CI成功と公開・本番権限は別判断。失敗時は既存アプリを維持し該当変更のみ停止。
## グラフ・アーカイブ
CHANGE_GRAPH.json のactiveはchanges/直下に存在。archive時は同じIDを保持し state=archived と archive_dir（実際の archive/ 配下ディレクトリ名）を記録、削除せず依存を追跡する。withdrawnは理由と参照先を記録し、依存先に残る限り利用不可。依存先のGOは機械的に認定しない。変更ID/依存/Requirement/Scenarioの追加変更時はグラフ・依存表・受入表・台帳を同一PRで更新しCIを通す。

## 部分実装と文書統合
変更全体の状態と個別PRの状態を区別する。純粋Domain/Applicationの基盤がmainに入っても、製品UI・権限・復旧・該当native QAが残る限りOpenSpec変更全体をVerified/Integrated/Archivedにしない。実機QAを必要とする既存UIの受入条件は実行前にPASSにせず、Draftの解除・機能統合は既存条件を満たすまで保留する。設計文書の統合はProposedの記録でありownerの採用判断ではない。
BaselineとValidationの共通gateは、採用済み既存安全契約と動作する仕様検証基盤のmain統合を確認する。全384項目の実装照合や変更全体の完了を意味しない。明示依存はCHANGE_GRAPH.jsonに従い、未完了を完了扱いしない。開発時ツールの導入・改善は製品機能のGOと独立し、Baseline完了前に検証基盤を準備できる。proposal/designの依存とGO条件もgraphと一致させる。

## 受入証跡の構造検証
ACCEPTANCE_EVIDENCE.json は active scenario の非 NOT RUN 状態と一対一で対応する。schema_version=1、results の各要素に requirement、scenario、status、source_sha（対象commit 40桁）、reference（test/fixture/run URL等）、environment、expected、actual、reviewer を記録する。N/Aは追加でowner_decision（明示承認の参照）を必須とする。NOT RUNには合格証跡を付与しない。再検証で結果を取り消す場合は以前の証跡をGit履歴に残し、現行表・JSONを同時更新する。Archive時は該当証跡をarchive文書へ移し現行表とJSONから同時除外する。Guardは参照構造だけを検査し、証跡の真正性、テスト結果、レビューの権限、N/Aの妥当性やowner GOを自動認定しない。
Git/Agent/Live IPCの必須owner_go依存は文書を揃えて書き換えただけでは削除・completedへ降格できない。変更が必要なら安全契約・ADR・Guardを独立レビューする。既存のLive LayoutのPrivacy依存などその他の製品条件も維持する。
