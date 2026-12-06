import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassApplication

private func importedFixture(locked: Bool = false) throws -> (GlassLayoutSnapshot, Data) {
  let id = GlassID()
  let placement = try GlassPlacement(x: -900, y: 100)
  let display = GlassLayoutDisplay(x: -1000, y: 0, width: 1000, height: 800)
  let snapshot = GlassLayoutSnapshot(
    revision: 4, topologyRevision: 2, display: display,
    glasses: [id: .init(id: id, placement: placement, isPositionLocked: locked)])
  let inspection = try InspectGlassLayoutUseCase.execute(snapshot: snapshot, grantedIDs: [id])
  let frame = try #require(inspection.glasses.first?.frame)
  let change = OfflineGlassLayoutPlan.Change(
    id: id.rawValue, before: frame, after: .init(x: 20, y: 30, width: 500, height: 300))
  let plan = OfflineGlassLayoutPlan(
    schemaVersion: 1, coordinateSpace: inspection.coordinateSpace, unit: inspection.unit,
    revision: "4", topologyRevision: "2", changes: [change])
  return (snapshot, try JSONEncoder().encode(plan))
}

@Test
func importedLayoutConvertsAndRevalidatesActualState() throws {
  let (snapshot, data) = try importedFixture()
  let preview = try ImportedGlassLayoutPlanning.preview(data: data, snapshot: snapshot)
  let after = try #require(preview.after.first)
  #expect(after.placement.x == -980)
  #expect(after.placement.y == 470)
  #expect(after.placement.width == 500)
  try preview.revalidate(against: snapshot)
}

@Test
func importedLayoutRejectsLockedStaleAndOversizedInput() throws {
  let (locked, data) = try importedFixture(locked: true)
  let id = try #require(locked.glasses.keys.first)
  #expect(throws: GlassLayoutPlanningError.lockedTarget(id)) {
    try ImportedGlassLayoutPlanning.preview(data: data, snapshot: locked)
  }
  let stale = GlassLayoutSnapshot(
    revision: 5, topologyRevision: 2, display: locked.display, glasses: locked.glasses)
  #expect(throws: ImportedGlassLayoutError.stalePlan) {
    try ImportedGlassLayoutPlanning.preview(data: data, snapshot: stale)
  }
  #expect(throws: ImportedGlassLayoutError.invalidInput) {
    try ImportedGlassLayoutPlanning.preview(
      data: Data(count: ImportedGlassLayoutPlanning.maximumBytes + 1), snapshot: stale)
  }
}

@Test
func importedLayoutRejectsTamperedBeforeAndOffscreenAfter() throws {
  let (snapshot, data) = try importedFixture()
  let original = try JSONDecoder().decode(OfflineGlassLayoutPlan.self, from: data)
  let change = try #require(original.changes.first)
  for tamperBefore in [true, false] {
    let rect = GlassLayoutInspection.Rect(x: -10, y: 20, width: 500, height: 300)
    let tampered = OfflineGlassLayoutPlan.Change(
      id: change.id, before: tamperBefore ? rect : change.before,
      after: tamperBefore ? change.after : rect)
    let plan = OfflineGlassLayoutPlan(
      schemaVersion: original.schemaVersion, coordinateSpace: original.coordinateSpace,
      unit: original.unit, revision: original.revision,
      topologyRevision: original.topologyRevision, changes: [tampered])
    let bytes = try JSONEncoder().encode(plan)
    #expect(throws: (any Error).self) {
      try ImportedGlassLayoutPlanning.preview(data: bytes, snapshot: snapshot)
    }
  }
}
