# add-typed-developer-workspace

## Why
ファイル整理をNote、Shelf、Smart、Launcherと統合し、開発環境を保存・再構成できるようにする。

## What Changes
- 型付きGlass、名前付きWorkspaceの配置・表示・外観、Note/Shelf/Smart/Launcherの最小機能。永続Collectionと複合コンテナは後続。
- Priority: P2. Proposed only. Existing security, release and recovery contracts remain unchanged.
- Dependencies/gates: extend-desktop-glass-core の配置/復旧契約。#684 visibility名前、#690 typed proposal、#691 session shelf の採否・差分。ADR-0005/0007/0009と既存物理store。
- Exclusions: see ../../README.md. No new authority or production integration without required owner review.

## Capabilities

### New Capabilities
- `typed-developer-workspace`: ファイル整理をNote、Shelf、Smart、Launcherと統合し、開発環境を保存・再構成できるようにする。

### Modified Capabilities
None. No existing OpenSpec main specs at baseline; reconcile with any later main specs before application.

## Impact
Domain/Application/Presentation and applicable adapters only; respect AGENTS.md. Existing Folder behavior remains functional if this change is NO-GO. No implementation, dependency, entitlement, migration writer, CI or release changes in this proposal.
