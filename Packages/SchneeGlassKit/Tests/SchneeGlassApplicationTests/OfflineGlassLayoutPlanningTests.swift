import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassApplication

private struct OfflineFixtureRequest: Encodable {
  let inspection: GlassLayoutInspection
  let targetIDs: [UUID]
  let columns: Int
}

private func offlineRequest(locked: Bool = false, unknown: Bool = false) throws
  -> OfflineGlassLayoutRequest
{
  let id = GlassID()
  let placement = try GlassPlacement(x: 20, y: 30)
  let display = GlassLayoutDisplay(x: 0, y: 0, width: 1200, height: 800)
  let snapshot = GlassLayoutSnapshot(
    revision: 4, topologyRevision: 2, display: display,
    glasses: [id: .init(id: id, placement: placement, isPositionLocked: locked)])
  let inspection = try InspectGlassLayoutUseCase.execute(snapshot: snapshot, grantedIDs: [id])
  let fixture = OfflineFixtureRequest(
    inspection: inspection, targetIDs: [unknown ? UUID() : id.rawValue], columns: 1)
  let data = try JSONEncoder().encode(fixture)
  return try JSONDecoder().decode(OfflineGlassLayoutRequest.self, from: data)
}

@Test
func offlineLayoutPlanPreservesRevisionAndConvertsBackToTopLeft() throws {
  let request = try offlineRequest()
  let result = try OfflineGlassLayoutPlanning.plan(request)
  let change = try #require(result.changes.first)
  #expect(result.revision == "4")
  #expect(result.topologyRevision == "2")
  #expect(change.before.x == 20)
  #expect(change.after.x == 12)
  #expect(change.after.y == 12)
  #expect(change.after.width == 1176)
  #expect(change.after.height == 776)
}

@Test
func offlineLayoutPlanRejectsLockedAndUnlistedTargets() throws {
  let locked = try offlineRequest(locked: true)
  let id = try #require(locked.targetIDs.first)
  #expect(throws: GlassLayoutPlanningError.lockedTarget(GlassID(rawValue: id))) {
    try OfflineGlassLayoutPlanning.plan(locked)
  }
  let unknown = try offlineRequest(unknown: true)
  #expect(throws: OfflineGlassLayoutError.unknownTarget) {
    try OfflineGlassLayoutPlanning.plan(unknown)
  }
}
