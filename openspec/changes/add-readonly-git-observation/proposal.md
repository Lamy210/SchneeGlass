# add-readonly-git-observation

## Why
Gitを使う開発者がブランチ・変更・Worktreeをデスクトップで判断できるようにする。Gitクライアントの代替ではない。

## What Changes
- 登録済みrepoのbranch/HEAD/status、変更badge、worktree一覧、freshness、明示的IDE/Terminal導線。diff/履歴・upstreamは後続検証。
- Priority: P1/P2. Proposed only. Existing security, release and recovery contracts remain unchanged.
- Dependencies/gates: 既存Developer marker/handoffと#688。既存security-scoped folder権限。任意プロセス起動やGit adapterはowner-reviewed ADRと隔離PoCに依存。
- Exclusions: see ../../README.md. No new authority or production integration without required owner review.

## Capabilities

### New Capabilities
- `git-observation`: Gitを使う開発者がブランチ・変更・Worktreeをデスクトップで判断できるようにする。Gitクライアントの代替ではない。

### Modified Capabilities
None. No existing OpenSpec main specs at baseline; reconcile with any later main specs before application.

## Impact
Domain/Application/Presentation and applicable adapters only; respect AGENTS.md. Existing Folder behavior remains functional if this change is NO-GO. No implementation, dependency, entitlement, migration writer, CI or release changes in this proposal.
