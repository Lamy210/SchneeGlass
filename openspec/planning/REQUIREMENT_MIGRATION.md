# 旧40要件の移行追跡
初回HEAD 053653e48b529b1114fa8eda3da114755bde08f9 の6変更を比較対象とする。旧要件名を一件ずつ新変更へ対応付け、延期部分を明記する。すべて新要件が実装済みという意味ではない。
| 旧capability / requirement | 新変更・扱い |
| --- | --- |
| desktop-glass-core / Layout and recovery | add-magnetic-layout + add-display-layout-recovery |
| desktop-glass-core / Peek and collapse | add-glass-peek-and-collapse |
| desktop-glass-core / Appearance transaction | extend-appearance-controls + MIGRATION_POLICY |
| desktop-glass-core / Bounded search | add-cross-glass-search |
| desktop-glass-core / Privacy masking | add-privacy-mode |
| desktop-glass-core / Resource lifecycle | optimize-glass-resource-lifecycle |
| desktop-glass-core / File navigation | Deferred: root/identity/copy先ADR後の独立change |
| typed-developer-workspace / Preserve Folder authority | introduce-typed-glass-schema |
| typed-developer-workspace / Named Workspace | add-named-workspace-persistence |
| typed-developer-workspace / Session Shelf | add-session-shelf-glass |
| typed-developer-workspace / Plain Note | add-note-glass |
| typed-developer-workspace / Smart view | add-smart-glass |
| typed-developer-workspace / Explicit launcher | add-launcher-glass |
| typed-developer-workspace / Workspace rollback | add-named-workspace-persistence + MIGRATION_POLICY |
| git-observation / Explicit repository scope | evaluate-git-readonly-adapter + add-worktree-observation |
| git-observation / Read only proof | evaluate-git-readonly-adapter |
| git-observation / Accurate status | add-git-status-observation |
| git-observation / Worktree association | add-worktree-observation |
| git-observation / File decorations | add-git-status-observation |
| git-observation / Bounded observation | evaluate-git-readonly-adapter + RESOURCE_BUDGET |
| agent-observation-hud / Opt in source | evaluate-agent-event-ingress + add-agent-session-observation |
| agent-observation-hud / Non-interfering hooks | evaluate-agent-event-ingress + AGENT_EVENT_CONTRACT |
| agent-observation-hud / Session state and freshness | add-agent-session-observation |
| agent-observation-hud / Attention inbox | add-agent-attention-inbox |
| agent-observation-hud / Context and usage provenance | add-agent-context-and-usage |
| agent-observation-hud / Minimal telemetry | evaluate-agent-event-ingress + THREAT_MODEL + AGENT_EVENT_CONTRACT |
| agent-observation-hud / Bounded HUD | add-agent-session-observation + RESOURCE_BUDGET |
| developer-workflow-views / Composite developer views | Deferred: 共通Developer表示mode統合は各adapterの個別UI後。既存Folder fallback維持 |
| developer-workflow-views / Spec and prompt workflow | add-spec-and-prompt-workflow |
| developer-workflow-views / Read only SCM | add-readonly-scm-observation |
| developer-workflow-views / Exact head evidence | add-readonly-scm-observation |
| developer-workflow-views / Provider team metadata | Deferred: provider対応version・正式event・変更重複の別change |
| developer-workflow-views / External handoff | add-launcher-glass + add-worktree-observation + add-agent-attention-inbox |
| scoped-live-glass-actions / Discover actual capabilities | add-scoped-live-layout-actions + CAPABILITY_MATRIX |
| scoped-live-glass-actions / Authenticated local session | evaluate-authenticated-local-ipc |
| scoped-live-glass-actions / Exact approval | add-scoped-live-layout-actions |
| scoped-live-glass-actions / Commit and read back | add-scoped-live-layout-actions |
| scoped-live-glass-actions / Bounded protocol | evaluate-authenticated-local-ipc + RESOURCE_BUDGET |
| scoped-live-glass-actions / No ambient authority | add-scoped-live-layout-actions + THREAT_MODEL |
| scoped-live-glass-actions / Gated action expansion | Deferred: appearance/Workspace actionの独立change（layout GO後） |

再レビュー補足: 旧要件の対応先は意味上の移行候補であり全細目の充足を保証しない。階層Navigation、複合Developer view、Team、外観/Workspace live action、appearance一括/継承、WorktreeとAgentの統合は独立変更に延期。重要な境界条件は新specの追加Requirementとscenarioで拘束する。
