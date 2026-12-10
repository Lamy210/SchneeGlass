# Typed Glass components — migration and acceptance (Proposed)

Owner review required before replacing the existing FolderSource-based configuration or creating a new mutation surface. This proposal does not change current schema, restore, runtime, file safety or public release gates.

## Scope

- Folder remains authoritative existing type; its ID, FolderSource, placement, security scope, watcher, copy/recovery and restore behavior remain intact.
- Note: app-owned bounded plain text only; no HTML/Markdown execution, attachments, external paths or sync. Draft editing, explicit Save/Cancel and read-only fallback on storage failure. Proposed initial 16 KiB UTF-8 per note; capacity limits require measurement and owner approval.
- Shelf: virtual references to explicitly selected existing visible direct-child items; no copied/moved original, no persistent arbitrary path or bookmark, no authority expansion. Initial session-only membership, maximum proposed 32 entries, stable referenced Glass ID + identity, explicit remove-reference (never delete). Revalidate existing root/item authority at each action; missing/changed references unavailable, no automatic retarget. Copy/drop onto Shelf disabled.
- Developer: retain existing Folder runtime and positive marker/handoff surface. No Git subprocess until separate read-only side-effect proof.
- Terminal: separate runtime only after terminal feasibility and authority ADR. Current raw-mode EPERM evidence is NO-GO, not a substitute by fake shell UI.
- Smart collection: deferred until identity and bounded search semantics are proven. No recursive index.

## Architecture and migration

Do not create dummy FolderSource or reinterpret unknown type as Folder. Separate immutable envelope (stable Glass ID, presentation/placement metadata, explicit component kind and per-kind payload) from per-type runtime owner. Existing config has required FolderSource and old format; propose a new versioned representation only after reviewing ADR-0005/0007/0009 and the physical state store. Exact old fixtures must decode without inventing IDs or changing bookmark/placement bytes. Unknown component kind, malformed payload or unsupported schema blocks mutation and enters non-destructive recovery; never discard unknown records and rewrite the remainder. No implicit fallback into an empty workspace.

Migration must stage new owned data, validate complete read-back, preserve prior recoverable configuration and use existing CAS/atomic ownership boundary. Downgrade/rollback behavior documented and tested before enabling writer. No user-source mutation or directory creation outside allowlist. Notes remain local; do not log text or include it in AI scope by default. Separate component-owned state from appearance, visibility, and layout. New stores require physical topology tests and capacity/recovery policy.

## Implementation sequence and acceptance

1. Pure type discriminant and old/new fixture tests; review compatibility before schema change. Reject unsupported/malformed data without writes.
2. Session-only Shelf Surface reusing current displayed item validation: stale identity, disconnected folder, duplicate references, bounded membership, explicit clear, no drop and original unchanged.
3. Note isolated editor and app-owned persistence: empty/large input, cancel/restart, CAS conflict, failed save and backup recovery. Do not mark persistence complete without real store integration.
4. Runtime composition: distinct lifecycles, retain existing Folder runtime through visibility/view changes, no watcher/scope allocated for Note/Shelf, recovery/read-only behavior, explicit removal confirmation. Verify macOS 15/26, ja/en, VoiceOver.
5. AI capability catalog only after each feature actually passes: per-type read/write scope, no ambient access; explicit native approval where appropriate.

All product integration, schema migration, and native QA are NOT RUN. This is a proposed implementation contract; existing Folder Glass must remain usable if the new components are blocked.

## Reconciliation with adopted OpenSpec planning structure

Use [typed schema](../openspec/changes/introduce-typed-glass-schema/proposal.md), [migration policy](../openspec/planning/MIGRATION_POLICY.md), [workspace persistence](../openspec/changes/add-named-workspace-persistence/proposal.md), [resource budget](../openspec/planning/RESOURCE_BUDGET.md), and [execution contract](../openspec/planning/EXECUTION_CONTRACT.md) as the current proposed gate contracts. This proposal does not itself adopt a new configuration authority. Logical component ownership does not imply multiple independent persistent commit authorities. Before enabling any writer, settle field ownership, compatibility, commit point, old writer exclusion and migration fault tests in an owner-reviewed ADR. P1 individual appearance preferences retain existing storage; cross-store atomicity is not claimed. Desired persisted generation and actual panel state must be distinguished; do not report success from persistence alone.

#691 integrated the pure in-memory SessionShelf reference model (not a visible Shelf Glass or file permission). Reuse it; keep session membership nonpersistent even if a Shelf component's configuration becomes persistent. A Note draft is memory-only until successful explicit save; do not imply unsaved text survives a crash. The proposed aggregate and per-component budgets require measurement and approval. Smart remains restricted to authorized snapshot results, no recursive indexing. No new schema writer, component runtime or authority is approved by merging this proposed note.
