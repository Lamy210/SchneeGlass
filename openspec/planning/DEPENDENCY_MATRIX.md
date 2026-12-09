# 依存関係
依存なしのPoC/純粋Domainは並行可能。全変更共通: 正本の確認、最新mainとの重複確認、strict検証、既存安全性guard。Baseline/CIの整備は統合前に確認するが純粋な調査を阻害しない。:GOは明示owner判定が必要。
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
| [add-named-workspace-persistence](../changes/add-named-workspace-persistence/proposal.md) | P2 | introduce-typed-glass-schema, add-display-layout-recovery |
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
| [add-scoped-live-layout-actions](../changes/add-scoped-live-layout-actions/proposal.md) | P3 | evaluate-authenticated-local-ipc:GO, add-magnetic-layout, add-display-layout-recovery |
Agent→Gitは必須依存にしない。Worktree紐付けは両adapterが利用可能な場合のみ後続統合。SCMはGitの承認済みrepo identityに依存。Live LayoutはAgent HUD/SCMに依存しない。共有coordinator・schema・localeは直列統合。DAGは作成時に循環チェック済み（公式CLIとは別）。
