# Semantic Glass layout planner — initial slice

Related: #653 (proposed AI03a). This is a pure Domain implementation, not an enabled AI action or user-visible feature. Existing release gates and safety contracts are unchanged.

- Input: ordered stable Glass IDs with current position-lock state, one caller-selected usable display frame in global AppKit logical points, columns, margin and gap.
- Output: ordered placements in global bottom-left coordinates. A single column represents a vertical stack; columns equal to target count represent a row. The last partial row is left-aligned.
- Reject invalid/nonfinite geometry, negative spacing, empty/over-limit targets (64), duplicate IDs, locked targets, impossible minimum sizes and out-of-frame results. No silent unlock or shrinking below the existing 240x160 pt minimum. No filesystem access, window operations, authorization or persistence.
- The planner uses a conservative absolute numeric input bound of 1,000,000 logical points to keep arithmetic well-conditioned. This is a provisional validation policy, not an OS display limit. Dimensions are rounded down to whole points. The selected targets do not overlap each other; unrelated windows are not considered.
- Current scope: single display per plan, row/column/grid only. Future work: semantic anchors/relative constraints, display discovery and topology revision, public top-left and normalized coordinate inputs, stable capability catalog, preview/apply/read-back/undo. The caller must revalidate IDs, lock, display and revision before applying any plan. No existing rescue-layout behavior is replaced.
- Tests: deterministic ordering, negative display origin, portrait, partial row, fractional dimensions, containment/non-overlap, invalid numbers/counts, lock, duplicate and minimum-size rejection. Run `swift test --package-path Packages/SchneeGlassKit --filter semanticGrid` on supported macOS; full repository checks required before merge. No claim of native UI or IPC validation.

## Preview and stale-state precondition

GlassLayoutPreview computes before/after from trusted app-owned snapshots, checks revision, topology and actual target placement/lock/identity, and returns typed failures on stale/missing/invalid state. It never authorizes, applies or commits a change. A future serialized application use case must capture fresh state, enforce grants and replay/expiry, check busy/recovery, perform persistence and actual panel read-back. The preview's before placements are not yet an Undo implementation. Tests cover state immutability, changed revisions/displays, human move, lock, deletion and invalid identity/geometry.

## Placement commit use case

CommitGlassLayoutUseCase revalidates a trusted current preview snapshot, loads configuration, rejects duplicate persisted identities and changed/missing target placements, preserves all unrelated configuration fields and Glasses, and commits selected placements through the existing conditional store. No-change plans do not write. Results contain placements only, not source/bookmark metadata. This is an Application-level building block, not wired to the composition root or external callers. A future UI owner must serialize human moves, lock/topology changes, outstanding saves and apply across suspension points; reconcile actual panel frames after commit, and explicitly handle partial/unknown outcomes. Unit fixtures exercise subset preservation, stale state, CAS conflict, failed saves and no-op.
