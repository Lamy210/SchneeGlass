# Design: add-typed-developer-workspace

## Context
Baseline c6f7c940c1fbe55b2483455052b399d4e64585b2; extend-desktop-glass-core の配置/復旧契約。#684 visibility名前、#690 typed proposal、#691 session shelf の採否・差分。ADR-0005/0007/0009と既存物理store。

## Goals / Non-Goals
型付きGlass、名前付きWorkspaceの配置・表示・外観、Note/Shelf/Smart/Launcherの最小機能。永続Collectionと複合コンテナは後続。
Not a permission grant; retain local-first, non-destructive safety, existing release and recovery rules. Deferred items are in ../../README.md.

## Decisions
既存FolderSourceを保持し、型付きenvelopeを明示schemaで段階導入。未知kindはread-only recoveryに落とす。Shelfはsessionのみ最大32、Noteはplain text 16KiBを初期案としowner reviewで確定。Smartは既存直下SnapshotのAND/OR/NOTの型付き条件のみ、regex/recursive indexingは別変更。Launcherは明示的な外部URL handoff、shell文字列なし。Workspaceの保存は安定IDとrevision付きplan。共有テンプレートは後続、個人path/bookmark/credentialを含まない。旧版downgradeは旧backupを明示復元、未知schemaを上書きしない。

## Risks / Trade-offs
- Unproven Sandbox or side effects: isolated synthetic signed proof, owner review; NO-GO retains current functionality.
- Stale or partial state: explicit Unknown/Unavailable, revalidation, no unsafe automatic retry.
- Performance and privacy: bounded resources and redacted diagnostics; measure macOS 15/26 and existing S01 baseline.
- Shared code or existing open PR conflicts: reconcile exact SHA and serialize common-file changes.
- Any schema change: old/new fixtures, explicit migration/rollback, physical ownership, CAS and backup; no destructive fallback.

## Validation and rollout
All gates initially NOT RUN. Domain tests first, isolated adapter PoC before new authority, native integration only after approval and exact-head CI. Test failures, cancellation, recovery, privacy, accessibility and resource usage. If an optional feature fails, leave it disabled rather than weaken security. Review decisions and measured limits before enabling. No release bypass.
