# Design: add-readonly-git-observation

## Context
Baseline c6f7c940c1fbe55b2483455052b399d4e64585b2; 既存Developer marker/handoffと#688。既存security-scoped folder権限。任意プロセス起動やGit adapterはowner-reviewed ADRと隔離PoCに依存。

## Goals / Non-Goals
登録済みrepoのbranch/HEAD/status、変更badge、worktree一覧、freshness、明示的IDE/Terminal導線。diff/履歴・upstreamは後続検証。
Not a permission grant; retain local-first, non-destructive safety, existing release and recovery rules. Deferred items are in ../../README.md.

## Decisions
候補は固定argv Git CLI（porcelain v2 -z、worktree list --porcelain -zの対応versionを検証）、libgit2、外部handoff。git statusはoptional index writeを抑止し、fsmonitor/hook/config/include/filter/helper/pager/環境変数・外部diff・ネットワーク・submodule等の副作用を敵対fixtureで検証。フラグだけでread-only保証としない。CLIとlibgit2の採用は未決。Git common-dirやlinked worktreeの外部参照には個別scopeと実体検証、権限不足時はUnavailable。NUL区切り・非UTF8・rename・unmerged・detached・unborn・bare・SHA256対応をfixtureで確認。repo/working tree identityを分け、single-flight/debounce、bounded output/time、期限切れ表示。初期上限案: 32 repo、64 worktree、出力1MiB、2秒timeout、同時2件（PoC後決定）。無断fetch/checkout/stage/commit/push/merge/reset/pruneは禁止。

## Risks / Trade-offs
- Unproven Sandbox or side effects: isolated synthetic signed proof, owner review; NO-GO retains current functionality.
- Stale or partial state: explicit Unknown/Unavailable, revalidation, no unsafe automatic retry.
- Performance and privacy: bounded resources and redacted diagnostics; measure macOS 15/26 and existing S01 baseline.
- Shared code or existing open PR conflicts: reconcile exact SHA and serialize common-file changes.
- Any schema change: old/new fixtures, explicit migration/rollback, physical ownership, CAS and backup; no destructive fallback.

## Validation and rollout
All gates initially NOT RUN. Domain tests first, isolated adapter PoC before new authority, native integration only after approval and exact-head CI. Test failures, cancellation, recovery, privacy, accessibility and resource usage. If an optional feature fails, leave it disabled rather than weaken security. Review decisions and measured limits before enabling. No release bypass.
