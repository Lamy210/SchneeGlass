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

private struct ExplicitFixtureRequest: Encodable {
  let inspection: GlassLayoutInspection
  let targets: [OfflineExplicitLayoutRequest.Target]
}

@Test
func explicitOfflinePlanRoundTripsThroughAuthoritativeImport() throws {
  let id = GlassID()
  let placement = try GlassPlacement(x: -900, y: 100)
  let snapshot = GlassLayoutSnapshot(
    revision: 4, topologyRevision: 2,
    display: GlassLayoutDisplay(x: -1000, y: 0, width: 1000, height: 800),
    glasses: [id: .init(id: id, placement: placement, isPositionLocked: false)])
  let inspection = try InspectGlassLayoutUseCase.execute(snapshot: snapshot, grantedIDs: [id])
  let frame = GlassLayoutInspection.Rect(x: 20, y: 30, width: 500, height: 300)
  let fixture = ExplicitFixtureRequest(
    inspection: inspection, targets: [.init(id: id.rawValue, frame: frame)])
  let request = try JSONDecoder().decode(
    OfflineExplicitLayoutRequest.self, from: JSONEncoder().encode(fixture))
  let plan = try OfflineGlassLayoutPlanning.planExplicit(request)
  #expect(plan.changes.first?.after == frame)
  let preview = try ImportedGlassLayoutPlanning.preview(
    data: JSONEncoder().encode(plan), snapshot: snapshot)
  #expect(preview.after.first?.placement.x == -980)
  #expect(preview.after.first?.placement.y == 470)
  try preview.revalidate(against: snapshot)
}

@Test
func explicitOfflinePlanRejectsLocksUnknownIDsDuplicatesAndOffscreenTargets() throws {
  let unlocked = try offlineRequest()
  let locked = try offlineRequest(locked: true)
  let id = try #require(unlocked.targetIDs.first)
  let lockedID = try #require(locked.targetIDs.first)
  let frame = GlassLayoutInspection.Rect(x: 0, y: 0, width: 500, height: 300)
  let target = OfflineExplicitLayoutRequest.Target(id: id, frame: frame)
  func request(
    _ inspection: GlassLayoutInspection, _ targets: [OfflineExplicitLayoutRequest.Target]
  ) throws -> OfflineExplicitLayoutRequest {
    let fixture = ExplicitFixtureRequest(inspection: inspection, targets: targets)
    return try JSONDecoder().decode(
      OfflineExplicitLayoutRequest.self, from: JSONEncoder().encode(fixture))
  }
  #expect(throws: GlassLayoutPlanningError.lockedTarget(GlassID(rawValue: lockedID))) {
    try OfflineGlassLayoutPlanning.planExplicit(
      request(locked.inspection, [.init(id: lockedID, frame: frame)]))
  }
  #expect(throws: OfflineGlassLayoutError.unknownTarget) {
    try OfflineGlassLayoutPlanning.planExplicit(
      request(unlocked.inspection, [.init(id: UUID(), frame: frame)]))
  }
  #expect(throws: GlassLayoutPlanningError.duplicateTarget(GlassID(rawValue: id))) {
    try OfflineGlassLayoutPlanning.planExplicit(request(unlocked.inspection, [target, target]))
  }
  let invalid = GlassLayoutInspection.Rect(x: 900, y: 0, width: 500, height: 300)
  #expect(throws: GlassLayoutPlanningError.insufficientSpace) {
    try OfflineGlassLayoutPlanning.planExplicit(
      request(unlocked.inspection, [.init(id: id, frame: invalid)]))
  }
}

@Test
func offlineGridPlansRespectNativeImportChangeLimit() throws {
  let ids = (0...ImportedGlassLayoutPlanning.maximumChanges).map { _ in GlassID() }
  let placement = try GlassPlacement(x: 20, y: 30)
  let snapshot = GlassLayoutSnapshot(
    revision: 4, topologyRevision: 2,
    display: GlassLayoutDisplay(x: 0, y: 0, width: 2400, height: 1600),
    glasses: Dictionary(
      uniqueKeysWithValues: ids.map { id in
        (id, GlassLayoutState(id: id, placement: placement, isPositionLocked: false))
      }))
  let inspection = try InspectGlassLayoutUseCase.execute(snapshot: snapshot, grantedIDs: Set(ids))
  func request(_ targets: [GlassID]) throws -> OfflineGlassLayoutRequest {
    let fixture = OfflineFixtureRequest(
      inspection: inspection, targetIDs: targets.map(\.rawValue), columns: 3)
    return try JSONDecoder().decode(
      OfflineGlassLayoutRequest.self, from: JSONEncoder().encode(fixture))
  }
  let maximum = Array(ids.prefix(ImportedGlassLayoutPlanning.maximumChanges))
  let plan = try OfflineGlassLayoutPlanning.plan(request(maximum))
  let preview = try ImportedGlassLayoutPlanning.preview(
    data: JSONEncoder().encode(plan), snapshot: snapshot)
  #expect(preview.after.count == ImportedGlassLayoutPlanning.maximumChanges)
  #expect(throws: GlassLayoutPlanningError.invalidTargetCount) {
    try OfflineGlassLayoutPlanning.plan(request(ids))
  }
}
