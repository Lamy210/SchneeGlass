import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassApplication

private func inspectionSnapshot() throws -> GlassLayoutSnapshot {
  let first = GlassID()
  let second = GlassID()
  let a = try GlassPlacement(x: -990, y: 500, displayHint: "Private display")
  let b = try GlassPlacement(x: -1100, y: 50, displayHint: "Other private display")
  return GlassLayoutSnapshot(
    revision: UInt64.max,
    topologyRevision: 7,
    display: GlassLayoutDisplay(
      x: -1000, y: 100, width: 1000, height: 800, displayHint: "Private display"),
    glasses: [
      first: .init(id: first, placement: a, isPositionLocked: true),
      second: .init(id: second, placement: b, isPositionLocked: false),
    ]
  )
}

@Test
func inspectionConvertsGeometryAndHidesUngrantedItems() throws {
  let snapshot = try inspectionSnapshot()
  let id = try #require(snapshot.glasses.first { $0.value.isPositionLocked }?.key)
  let result = try InspectGlassLayoutUseCase.execute(snapshot: snapshot, grantedIDs: [id])
  let item = try #require(result.glasses.first)
  #expect(result.schemaVersion == 1)
  #expect(result.revision == String(UInt64.max))
  #expect(result.coordinateSpace == "display_visible_frame_top_left")
  #expect(result.unit == "logical_point")
  #expect(result.glasses.count == 1)
  #expect(item.id == id.rawValue)
  #expect(item.frame.x == 10)
  #expect(item.frame.y == 140)
  #expect(item.isPositionLocked)
  #expect(result.visibleFrame.width == 1000)
  #expect(result.visibleFrame.height == 800)

  let bytes = try JSONEncoder().encode(result)
  let json = String(decoding: bytes, as: UTF8.self)
  #expect(!json.contains("Private display"))
  #expect(!json.contains("displayHint"))
  #expect(!json.contains("bookmarkData"))
  #expect(!json.contains("lastKnownPath"))
  #expect(try JSONDecoder().decode(GlassLayoutInspection.self, from: bytes) == result)
}

@Test
func inspectionDefaultsToNoItemsAndPreservesOffscreenCoordinates() throws {
  let snapshot = try inspectionSnapshot()
  let empty = try InspectGlassLayoutUseCase.execute(snapshot: snapshot, grantedIDs: [])
  #expect(empty.glasses.isEmpty)
  let id = try #require(snapshot.glasses.first { !$0.value.isPositionLocked }?.key)
  let result = try InspectGlassLayoutUseCase.execute(snapshot: snapshot, grantedIDs: [id])
  let item = try #require(result.glasses.first)
  #expect(item.frame.x == -100)
  #expect(item.frame.y == 590)
}

@Test
func inspectionRejectsNonfiniteGrantedState() throws {
  let id = GlassID()
  let p = try GlassPlacement(x: .infinity, y: 0)
  let snapshot = GlassLayoutSnapshot(
    revision: 1,
    topologyRevision: 1,
    display: GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 800),
    glasses: [id: .init(id: id, placement: p, isPositionLocked: false)]
  )
  #expect(throws: InspectGlassLayoutError.invalidTargetState) {
    try InspectGlassLayoutUseCase.execute(snapshot: snapshot, grantedIDs: [id])
  }
  let empty = try InspectGlassLayoutUseCase.execute(snapshot: snapshot, grantedIDs: [])
  #expect(empty.glasses.isEmpty)
}
