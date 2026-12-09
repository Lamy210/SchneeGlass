# add-developer-workflow-views

## Why
Git・AI監視・仕様・PR/CIを作業環境に集約し、既存IDE/Terminalへの導線を短縮する。

## What Changes
- Repository/Worktree/Changes・Attention/Contextの合成表示、Spec/Prompt/Taskのローカル補助、GitHub PR/CIのread-only連携を別gateで追加。Team/Subagentは公式に提供される観測情報のみ。
- Priority: P2/P3. Proposed only. Existing security, release and recovery contracts remain unchanged.
- Dependencies/gates: add-typed-developer-workspace、add-readonly-git-observation、add-agent-observation-hud の該当機能がGOの場合のみ表示。SCM通信・credentialの別ADR。SchneeEngineeringは外部providerとして将来候補。
- Exclusions: see ../../README.md. No new authority or production integration without required owner review.

## Capabilities

### New Capabilities
- `developer-workflow-views`: Git・AI監視・仕様・PR/CIを作業環境に集約し、既存IDE/Terminalへの導線を短縮する。

### Modified Capabilities
None. No existing OpenSpec main specs at baseline; reconcile with any later main specs before application.

## Impact
Domain/Application/Presentation and applicable adapters only; respect AGENTS.md. Existing Folder behavior remains functional if this change is NO-GO. No implementation, dependency, entitlement, migration writer, CI or release changes in this proposal.
