# Design: add-scoped-live-glass-actions

## Context
Baseline c6f7c940c1fbe55b2483455052b399d4e64585b2; ADR-0013 Proposed、#689 IPC proposal、既存offline CLI/MCPとclipboard、extend-desktop-glass-core。typed workspaceは対応action追加前。Agent観測とは独立。

## Goals / Non-Goals
共通Action Catalog、認証済みlocal IPC、read/preview/native approval/commit/read-back、CLI/MCP。外観/Workspaceはlayout gate後の段階的拡張。
Not a permission grant; retain local-first, non-destructive safety, existing release and recovery rules. Deferred items are in ../../README.md.

## Decisions
XPC vs private Unix socket vs clipboardを既存提案に沿って比較。署名済みSandbox proof、同一UID/PIDやclient UUIDだけで認証しない。native pairing、server-held scope、session disconnect/revoke。existing approval registry 30秒monotonic、最大32、一回限り、exact before/after・revision・topology・対象/action/sessionをbind。最初はread/preview/native-confirmed layout applyだけ。1MiB以下のframe、bounded concurrency/timeout、unknown outcomeの自動retry禁止。共通Application Use Case、MainActor coordinator、CAS/補償・実測read-back。初期はoffline/clipboard fallbackを維持。新規entitlement、raw path、bookmark、任意shell、他アプリ操作、原本mutationなし。Agent eventをaction authorityにしない。

## Risks / Trade-offs
- Unproven Sandbox or side effects: isolated synthetic signed proof, owner review; NO-GO retains current functionality.
- Stale or partial state: explicit Unknown/Unavailable, revalidation, no unsafe automatic retry.
- Performance and privacy: bounded resources and redacted diagnostics; measure macOS 15/26 and existing S01 baseline.
- Shared code or existing open PR conflicts: reconcile exact SHA and serialize common-file changes.
- Any schema change: old/new fixtures, explicit migration/rollback, physical ownership, CAS and backup; no destructive fallback.

## Validation and rollout
All gates initially NOT RUN. Domain tests first, isolated adapter PoC before new authority, native integration only after approval and exact-head CI. Test failures, cancellation, recovery, privacy, accessibility and resource usage. If an optional feature fails, leave it disabled rather than weaken security. Review decisions and measured limits before enabling. No release bypass.
