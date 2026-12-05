import Testing

@testable import SchneeGlassDomain

private func previewFixture(
  id: GlassID,
  x: Double = 20,
  revision: UInt64 = 1,
  topology: UInt64 = 1,
  locked: Bool = false,
  display: GlassLayoutDisplay = GlassLayoutDisplay(x: 0, y: 0, width: 1200, height: 800)
) throws -> GlassLayoutSnapshot {
  let placement = try GlassPlacement(x: x, y: 20)
  return GlassLayoutSnapshot(
    revision: revision,
    topologyRevision: topology,
    display: display,
    glasses: [id: GlassLayoutState(id: id, placement: placement, isPositionLocked: locked)]
  )
}

@Test
func layoutPreviewCapturesBeforeAndAfterWithoutChangingSource() throws {
  let id = GlassID()
  let snapshot = try previewFixture(id: id)
  let preview = try GlassLayoutPreview.grid(targetIDs: [id], snapshot: snapshot, columns: 1)
  #expect(preview.before.first?.placement.x == 20)
  #expect(preview.after.first?.placement.x == 12)
  #expect(snapshot.glasses[id]?.placement.x == 20)
  try preview.revalidate(against: snapshot)
}

@Test
func layoutPreviewRejectsChangedRevisionAndTopology() throws {
  let id = GlassID()
  let snapshot = try previewFixture(id: id)
  let preview = try GlassLayoutPreview.grid(targetIDs: [id], snapshot: snapshot, columns: 1)
  let changedRevision = try previewFixture(id: id, revision: 2)
  let changedTopology = try previewFixture(id: id, topology: 2)
  let changedDisplay = try previewFixture(
    id: id, display: GlassLayoutDisplay(x: 0, y: 0, width: 800, height: 600))
  #expect(throws: GlassLayoutPreviewError.staleRevision) {
    try preview.revalidate(against: changedRevision)
  }
  #expect(throws: GlassLayoutPreviewError.staleTopology) {
    try preview.revalidate(against: changedTopology)
  }
  #expect(throws: GlassLayoutPreviewError.staleTopology) {
    try preview.revalidate(against: changedDisplay)
  }
}

@Test
func layoutPreviewRejectsChangedPositionLockAndMissingTarget() throws {
  let id = GlassID()
  let snapshot = try previewFixture(id: id)
  let preview = try GlassLayoutPreview.grid(targetIDs: [id], snapshot: snapshot, columns: 1)
  let moved = try previewFixture(id: id, x: 40)
  let locked = try previewFixture(id: id, locked: true)
  let missing = try previewFixture(id: GlassID())
  for changed in [moved, locked, missing] {
    #expect(throws: GlassLayoutPreviewError.changedTarget(id)) {
      try preview.revalidate(against: changed)
    }
  }
  #expect(throws: GlassLayoutPlanningError.lockedTarget(id)) {
    try GlassLayoutPreview.grid(targetIDs: [id], snapshot: locked, columns: 1)
  }
  #expect(throws: GlassLayoutPreviewError.unknownTarget(id)) {
    try GlassLayoutPreview.grid(targetIDs: [id], snapshot: missing, columns: 1)
  }
}

@Test
func layoutPreviewRejectsNonfiniteOrMismatchedState() throws {
  let id = GlassID()
  let invalid = try previewFixture(id: id, x: .nan)
  #expect(throws: GlassLayoutPreviewError.invalidTargetState(id)) {
    try GlassLayoutPreview.grid(targetIDs: [id], snapshot: invalid, columns: 1)
  }
  let misplaced = GlassLayoutState(
    id: GlassID(), placement: try GlassPlacement(x: 0, y: 0), isPositionLocked: false)
  let wrongIdentity = GlassLayoutSnapshot(
    revision: 1, topologyRevision: 1, display: invalid.display, glasses: [id: misplaced])
  #expect(throws: GlassLayoutPreviewError.invalidTargetState(id)) {
    try GlassLayoutPreview.grid(targetIDs: [id], snapshot: wrongIdentity, columns: 1)
  }
}
