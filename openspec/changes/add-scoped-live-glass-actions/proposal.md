# add-scoped-live-glass-actions

## Why
外部AIがSchneeGlass自身の配置・外観・Workspaceを安全に発見・計画・操作できるようにする。観測HUDとは分離し製品の主目的を維持する。

## What Changes
- 共通Action Catalog、認証済みlocal IPC、read/preview/native approval/commit/read-back、CLI/MCP。外観/Workspaceはlayout gate後の段階的拡張。
- Priority: P1 PoC / P3 production. Proposed only. Existing security, release and recovery contracts remain unchanged.
- Dependencies/gates: ADR-0013 Proposed、#689 IPC proposal、既存offline CLI/MCPとclipboard、extend-desktop-glass-core。typed workspaceは対応action追加前。Agent観測とは独立。
- Exclusions: see ../../README.md. No new authority or production integration without required owner review.

## Capabilities

### New Capabilities
- `scoped-live-glass-actions`: 外部AIがSchneeGlass自身の配置・外観・Workspaceを安全に発見・計画・操作できるようにする。観測HUDとは分離し製品の主目的を維持する。

### Modified Capabilities
None. No existing OpenSpec main specs at baseline; reconcile with any later main specs before application.

## Impact
Domain/Application/Presentation and applicable adapters only; respect AGENTS.md. Existing Folder behavior remains functional if this change is NO-GO. No implementation, dependency, entitlement, migration writer, CI or release changes in this proposal.
