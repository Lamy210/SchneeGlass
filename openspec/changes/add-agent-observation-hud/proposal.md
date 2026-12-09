# add-agent-observation-hud

## Why
Claude Codeの並行セッションの質問・承認待ち、Context残量、利用量を見逃さない。AI制御ではなく観測専用の任意HUDを提供する。

## What Changes
- Claude Code公式Hooks/Status Lineを起点とするopt-in Adapter、Session/Attention/Context/Usage、Worktree関連付け、macOS通知。Teamや他providerは拡張候補。
- Priority: P1/P2. Proposed only. Existing security, release and recovery contracts remain unchanged.
- Dependencies/gates: 独立した観測用ingressのowner-reviewed ADRとsigned sandbox PoC。Git観測はworktree関連付けの拡張にのみ依存。Live MCPの権限を使い回さない。
- Exclusions: see ../../README.md. No new authority or production integration without required owner review.

## Capabilities

### New Capabilities
- `agent-observation-hud`: Claude Codeの並行セッションの質問・承認待ち、Context残量、利用量を見逃さない。AI制御ではなく観測専用の任意HUDを提供する。

### Modified Capabilities
None. No existing OpenSpec main specs at baseline; reconcile with any later main specs before application.

## Impact
Domain/Application/Presentation and applicable adapters only; respect AGENTS.md. Existing Folder behavior remains functional if this change is NO-GO. No implementation, dependency, entitlement, migration writer, CI or release changes in this proposal.
