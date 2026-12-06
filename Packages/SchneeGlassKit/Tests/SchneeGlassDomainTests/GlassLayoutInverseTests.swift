import Testing

@testable import SchneeGlassDomain

@Test
func layoutInverseRestoresBeforeAndRejectsSubsequentMoves() throws {
  let id = GlassID()
  let original = try GlassPlacement(x: 20, y: 40)
  let display = GlassLayoutDisplay(x: 0, y: 0, width: 1200, height: 800)
  let first = GlassLayoutSnapshot(
    revision: 1, topologyRevision: 1, display: display,
    glasses: [id: .init(id: id, placement: original, isPositionLocked: false)])
  let preview = try GlassLayoutPreview.grid(targetIDs: [id], snapshot: first, columns: 1)
  let applied = try #require(preview.after.first)
  let current = GlassLayoutSnapshot(
    revision: 2, topologyRevision: 1, display: display,
    glasses: [id: .init(id: id, placement: applied.placement, isPositionLocked: false)])
  let undo = try preview.inverse(snapshot: current)
  #expect(undo.after.first?.placement == original)
  try undo.revalidate(against: current)

  #expect(throws: GlassLayoutPreviewError.changedTarget(id)) {
    try preview.inverse(snapshot: first)
  }
  let changedDisplay = GlassLayoutSnapshot(
    revision: 2, topologyRevision: 2, display: display, glasses: current.glasses)
  #expect(throws: GlassLayoutPreviewError.staleTopology) {
    try preview.inverse(snapshot: changedDisplay)
  }
}
