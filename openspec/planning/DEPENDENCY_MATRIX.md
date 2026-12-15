# 依存関係
機械判定の正本は CHANGE_GRAPH.json。表は同じ内容を示す。completedは実装・検証・採用レビュー・main統合の証跡を確認した状態であり、branch/PR作成やCI成功だけではない。owner_goはPoCの完了と対象version/OS/権限を限定したowner承認の両方。状態はこのファイルへの自己申告で承認されない。
| 変更 | 優先 | 必須依存 |
| --- | --- | --- |
| [establish-openspec-baseline](../changes/establish-openspec-baseline/proposal.md) | P0 | なし（共通条件のみ） |
| [add-openspec-validation-ci](../changes/add-openspec-validation-ci/proposal.md) | P0 | establish-openspec-baseline |
| [add-glass-peek-and-collapse](../changes/add-glass-peek-and-collapse/proposal.md) | P1 | なし（共通条件のみ） |
| [add-magnetic-layout](../changes/add-magnetic-layout/proposal.md) | P1 | なし（共通条件のみ） |
| [add-display-layout-recovery](../changes/add-display-layout-recovery/proposal.md) | P1 | add-magnetic-layout |
| [extend-appearance-controls](../changes/extend-appearance-controls/proposal.md) | P1 | なし（共通条件のみ） |
| [add-cross-glass-search](../changes/add-cross-glass-search/proposal.md) | P1 | なし（共通条件のみ） |
| [add-privacy-mode](../changes/add-privacy-mode/proposal.md) | P1 | なし（共通条件のみ） |
| [optimize-glass-resource-lifecycle](../changes/optimize-glass-resource-lifecycle/proposal.md) | P1 | なし（共通条件のみ） |
| [introduce-typed-glass-schema](../changes/introduce-typed-glass-schema/proposal.md) | P1 | なし（共通条件のみ） |
| [add-named-workspace-persistence](../changes/add-named-workspace-persistence/proposal.md) | P2 | introduce-typed-glass-schema, add-display-layout-recovery, extend-appearance-controls |
| [add-note-glass](../changes/add-note-glass/proposal.md) | P2 | introduce-typed-glass-schema |
| [add-session-shelf-glass](../changes/add-session-shelf-glass/proposal.md) | P2 | introduce-typed-glass-schema |
| [add-smart-glass](../changes/add-smart-glass/proposal.md) | P2 | introduce-typed-glass-schema, add-cross-glass-search |
| [add-launcher-glass](../changes/add-launcher-glass/proposal.md) | P2 | introduce-typed-glass-schema |
| [evaluate-git-readonly-adapter](../changes/evaluate-git-readonly-adapter/proposal.md) | P1 | なし（共通条件のみ） |
| [add-git-status-observation](../changes/add-git-status-observation/proposal.md) | P1 | evaluate-git-readonly-adapter:GO |
| [add-worktree-observation](../changes/add-worktree-observation/proposal.md) | P2 | add-git-status-observation |
| [evaluate-agent-event-ingress](../changes/evaluate-agent-event-ingress/proposal.md) | P1 | なし（共通条件のみ） |
| [add-agent-session-observation](../changes/add-agent-session-observation/proposal.md) | P1 | evaluate-agent-event-ingress:GO |
| [add-agent-attention-inbox](../changes/add-agent-attention-inbox/proposal.md) | P1 | add-agent-session-observation |
| [add-agent-context-and-usage](../changes/add-agent-context-and-usage/proposal.md) | P2 | add-agent-session-observation |
| [add-spec-and-prompt-workflow](../changes/add-spec-and-prompt-workflow/proposal.md) | P2 | introduce-typed-glass-schema |
| [add-readonly-scm-observation](../changes/add-readonly-scm-observation/proposal.md) | P3 | add-git-status-observation |
| [evaluate-authenticated-local-ipc](../changes/evaluate-authenticated-local-ipc/proposal.md) | P1 | なし（共通条件のみ） |
| [add-scoped-live-layout-actions](../changes/add-scoped-live-layout-actions/proposal.md) | P3 | evaluate-authenticated-local-ipc:GO, add-magnetic-layout, add-display-layout-recovery, add-privacy-mode |
| [add-radial-launcher-core](../changes/add-radial-launcher-core/proposal.md) | P1 | add-launcher-glass, add-privacy-mode |
| [add-radial-launcher-customization](../changes/add-radial-launcher-customization/proposal.md) | P1 | add-radial-launcher-core, introduce-typed-glass-schema |
| [add-radial-launcher-gestures](../changes/add-radial-launcher-gestures/proposal.md) | P1 | add-radial-launcher-core, add-radial-launcher-customization |
| [add-context-aware-radial-launcher](../changes/add-context-aware-radial-launcher/proposal.md) | P2 | add-radial-launcher-customization, add-cross-glass-search, add-privacy-mode |
| [add-developer-radial-actions](../changes/add-developer-radial-actions/proposal.md) | P2 | add-radial-launcher-core, add-worktree-observation, add-spec-and-prompt-workflow, add-named-workspace-persistence, add-privacy-mode |
| [add-agent-radial-integration](../changes/add-agent-radial-integration/proposal.md) | P2 | add-radial-launcher-core, add-agent-session-observation, add-agent-attention-inbox, add-privacy-mode |
| [add-radial-appearance-studio](../changes/add-radial-appearance-studio/proposal.md) | P2 | add-radial-launcher-customization, extend-appearance-controls |
| [evaluate-radial-plugin-sdk](../changes/evaluate-radial-plugin-sdk/proposal.md) | P3 | add-radial-launcher-core, add-privacy-mode |
共通ゲート: baseline/validationの採用は製品変更のmain統合前に確認。baselineとvalidation自身にはこの共通ゲートを適用しない。隔離調査、synthetic fixture、純粋Domainは先行可。全体のP0公開条件は独立。Agent観測はGit/Liveに依存しない。明示Worktree紐付けとDeveloper合成ビューは後続変更（両adapter必要）。外観の個別設定は既存ストアのみ、複数ストアをまたぐ一括設定はWorkspace migration採用後。共有Coordinator/locale/schemaは単一integratorが直列統合。
依存の表・proposal・designの宣言はGuardで照合する。宣言の重複、欠損、リンク先不一致、GOの欠落を拒否する。graphは引き続き正本。
