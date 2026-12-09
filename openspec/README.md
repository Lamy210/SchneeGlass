# SchneeGlass OpenSpec adoption (proposed)

Baseline: c6f7c940c1fbe55b2483455052b399d4e64585b2. All change artifacts are proposals, not implemented capabilities or approved ADRs. There were no existing OpenSpec main specs at this baseline; existing Markdown/ADR contracts remain authoritative. ADDED deltas define new incremental capability contracts and do not claim all existing behavior is absent. Before implementation reconcile latest main, open PRs and any archived specs. No generated agent integration, CLI installation, runtime or CI modification in this PR.

## Change plan
| Change | Priority | dependency / gate |
| --- | --- | --- |
| [extend-desktop-glass-core](changes/extend-desktop-glass-core/proposal.md) | P1 | 既存main、#683 Fit/Fill・#685 planner・#687 presets の採否と最新diffを先に確認。#519/#547/#520/#561/#589は独立した既存公開条件。 |
| [add-typed-developer-workspace](changes/add-typed-developer-workspace/proposal.md) | P2 | extend-desktop-glass-core の配置/復旧契約。#684 visibility名前、#690 typed proposal、#691 session shelf の採否・差分。ADR-0005/0007/0009と既存物理store。 |
| [add-readonly-git-observation](changes/add-readonly-git-observation/proposal.md) | P1/P2 | 既存Developer marker/handoffと#688。既存security-scoped folder権限。任意プロセス起動やGit adapterはowner-reviewed ADRと隔離PoCに依存。 |
| [add-agent-observation-hud](changes/add-agent-observation-hud/proposal.md) | P1/P2 | 独立した観測用ingressのowner-reviewed ADRとsigned sandbox PoC。Git観測はworktree関連付けの拡張にのみ依存。Live MCPの権限を使い回さない。 |
| [add-developer-workflow-views](changes/add-developer-workflow-views/proposal.md) | P2/P3 | add-typed-developer-workspace、add-readonly-git-observation、add-agent-observation-hud の該当機能がGOの場合のみ表示。SCM通信・credentialの別ADR。SchneeEngineeringは外部providerとして将来候補。 |
| [add-scoped-live-glass-actions](changes/add-scoped-live-glass-actions/proposal.md) | P1 PoC / P3 production | ADR-0013 Proposed、#689 IPC proposal、既存offline CLI/MCPとclipboard、extend-desktop-glass-core。typed workspaceは対応action追加前。Agent観測とは独立。 |

## Product scope and decision
Primary product: safe native personal desktop workspace, externally AI-operable through explicit scoped actions (existing Desktop Workspace proposal §6A). New optional Git-aware and Claude Code observation views are requested expansion, not a replacement for that goal or an agent orchestrator. Approval authority is never delegated to the HUD. Claude Code is first provider; Codex/OpenCode/Cursor use adapters only after provider-specific validation. SchneeEngineering remains external orchestration; no scheduling/agent spawning/automatic permission approval.

## Catalog reconciliation
| Previous catalog area | Implementation change / disposition |
| --- | --- |
| CORE/WIN/AP/FILE/UX/PERF/SEC | desktop core + existing safety/release contracts; no duplicate implementation |
| WS/RULE and typed Glass | typed workspace; Folder/Smart/Shelf/Note/Launcher first |
| GIT/GF/WT/DEV | readonly Git observation; advanced diff/history/overlap later |
| AG/AT/CTX/USG | observation HUD; optional source; unknown must remain unknown |
| TEAM/CFG/WF/RES/SCM | developer workflow views; settings inspection only explicit selected source; process monitoring separate PoC |
| AI/EXT | scoped live actions; declarative SDK/import/export future |
| P0 | existing #519/#547/#520/#561/#589; no release condition removed or replaced |

Deferred: persistent Collection, generic nested composition, template import/export and theme sharing, animation/video wallpaper, Web/Monitor/Calendar/Clipboard/Media/Weather/Feed/Document/Timer Glass, arbitrary plugin SDK, automatic rules beyond read-only query, remote agents, provider router/cost aggregation beyond supported data, repo history/diff advanced functions, GitLab/Enterprise custom endpoints, process/port metrics, unattended actions, embedded Terminal (current signed PTY raw-mode EPERM NO-GO). These are not active requirements and need separate changes and approval. External Terminal remains fallback. No automatic source mutation, Git checkout/stage/commit/push/merge, arbitrary command, source deletion, agent approval or Full Disk Access.

## Execution policy
1. Verify exact main, PR conflicts and existing release gates first. One implementation PR = one conceptual change. Independent lanes can run in parallel; shared coordinator/locale/store changes serialize. A Draft spec PR merge is not acceptance of an ADR or grant.
2. Isolated synthetic fixtures and signed PoC first for new authority or transport. NO-GO leaves existing app working. Record explicit owner approval before integrating a new adapter, schema writer or network capability. No fallback that weakens Sandbox.
3. Test success/failure/cancel/rollback; architecture/public/file guards, Swift format, package tests, macOS 15 and canonical macOS CI, candidate if applicable. Native QA ja/en, VoiceOver, 1/4/8/16 Glass S01 soak; record actual measurements. Tentative targets (not measured/SLO): average idle CPU <1%, 4 Glass RSS <=200 MB, 16 <=400 MB, workspace switch p95 <=500 ms; define hardware/workload/measurement and adjust after baseline. Zero source mutations and no data loss are hard constraints. Existing release governance remains separate.
4. Before apply run OpenSpec CLI validation, verify current CLI version; use `openspec validate <change-id> --strict` and `openspec status --change <change-id>`. No CLI execution is claimed by this draft. Mark tasks only with evidence. Archive only after all applicable requirements have been implemented and verified; no speculative main specs.

## References
- https://openspec.dev/docs/schemas/spec-driven
- https://code.claude.com/docs/en/hooks
- https://code.claude.com/docs/en/statusline
- https://code.claude.com/docs/en/settings
- https://git-scm.com/docs/git-status
- https://git-scm.com/docs/git-worktree
- ../AGENTS.md, ../ARCHITECTURE.md, ../SECURITY.md, ../docs/DESKTOP_WORKSPACE_EXPANSION_PROPOSAL.md, ../docs/adr/0013-local-layout-approval.md
- Related proposals #689 and #690, not accepted ADRs; #683/#684/#685/#687/#688/#691 remain unmerged at baseline.
