# Git観測の許可・禁止（採用前PoC）
参考 https://git-scm.com/docs/git-status / https://git-scm.com/docs/git-worktree 。方式はCLI/libgit2/外部handoffを比較。固定argvの候補は status porcelain v2 -z、worktree list --porcelain -z、検証済みHEAD/branch取得。version別対応を確認する。任意argv/外部diff/credential helper/shell、fetch/checkout/stage/commit/push/merge/reset/pruneは禁止。--no-optional-locks等は対策候補でありread-only証明ではない。
| 検証 | 合格条件 |
| --- | --- |
| index/refs/config/object/worktree | 観測前後の内容・metadata・作成/変更/削除が0 |
| fsmonitor/hook/filter/pager/diff/helper/config include/env | 任意process実行0、禁止領域読取0 |
| partial clone/promisor/submodule | 意図しないnetwork 0、lazy fetchなし |
| linked gitdir/commondir/symlink/alternates | 個別許可root外の読取を拒否 |
| argv/output parser | NUL、非UTF8、rename、unmerged、unborn、detached、bare、SHA256、不正record |
| timeout/cancel/flood | 子・孫processを回収、bounded output、Unknown |
| 同時Git更新 | stale/partial表示、誤Cleanなし |
署名Sandbox macOS15/26の合成repoで観測。before/after hashだけでは一時変更・実行・アクセスを証明できないため、隔離fixtureでprocess/通信/ファイルアクセスを観測する手段も証明する。判定不能はINCONCLUSIVE、製品には組み込まない。rootとmetadata identity、scope再検証、TOCTOUの残余リスクをADRに記録。CLIとlibgit2の採用は未決。最大32 repo/64 worktree、1MiB、2秒、並行2件は初期案。全体予算に従う。明示owner GO後のみ固定adapterを追加し、fallbackは既存外部handoff。

## 競合・参照先・証跡の補強
許可はroot path文字列ではなく選択済みscopeと実体identityに結び付け、metadata pathのsymlink/commondir/alternates/config includeを解決して許可を確認する。許可外の「存在確認」自体を情報取得として扱う。TOCTOUを完全に閉じられない場合はsafe fallback。Gitを読み取り専用にするためにユーザーconfigやindexを変更することは禁止。Gitが許可root内のmalicious fixtureで任意実行できないことを確認する。実行前後にidentity/revision確認と取得範囲のfreshnessを明示、Git statusをトランザクションsnapshotと誤認しない。結果が不完全ならUnknown/Partial。bareにはworktree状態を捏造しない。大規模出力timeoutでも部分結果からCleanを導かない。
PoC成果物: 採用候補/version/license、正確な許可operation・固定argv/API、config/env/外部IO制御、観測手段のpositive/negative control、各OS署名条件、禁止副作用0の証跡、未観測経路と残余リスク、owner GO/NO-GO/INCONCLUSIVE。判定対象を超えたGit機能追加には再評価が必要。
