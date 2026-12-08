import Foundation
import Testing

@testable import SchneeGlassDomain

@Test
func multiDisplayGridKeepsGroupOrderAndGlobalCoordinates() throws {
  let left = UUID()
  let right = UUID()
  let a = GlassLayoutTarget(id: GlassID())
  let b = GlassLayoutTarget(id: GlassID())
  let c = GlassLayoutTarget(id: GlassID())
  let displays = [
    left: GlassLayoutDisplay(x: -1200, y: -80, width: 1200, height: 800),
    right: GlassLayoutDisplay(x: 0, y: 0, width: 800, height: 1200),
  ]
  let groups = [
    MultiDisplayGlassLayoutGroup(displayID: left, targets: [a], columns: 1, margin: 0),
    MultiDisplayGlassLayoutGroup(displayID: right, targets: [b, c], columns: 1, margin: 0, gap: 0),
  ]
  let plan = try MultiDisplayGlassLayoutPlanner.grid(groups: groups, displays: displays)
  #expect(plan.map(\.displayID) == [left, right, right])
  #expect(plan.map { $0.layout.id } == [a.id, b.id, c.id])
  #expect(plan.map { $0.layout.placement.x } == [-1200, 0, 0])
  #expect(plan.map { $0.layout.placement.y } == [-80, 600, 0])
  #expect(plan == (try MultiDisplayGlassLayoutPlanner.grid(groups: groups, displays: displays)))
}

@Test
func multiDisplayGridRejectsMissingDuplicateAndOverlappingDisplays() {
  let a = UUID()
  let b = UUID()
  let frame = GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 800)
  let first = MultiDisplayGlassLayoutGroup(
    displayID: a, targets: [.init(id: GlassID())], columns: 1)
  let second = MultiDisplayGlassLayoutGroup(
    displayID: b, targets: [.init(id: GlassID())], columns: 1)
  #expect(throws: MultiDisplayGlassLayoutError.unknownDisplay(b)) {
    try MultiDisplayGlassLayoutPlanner.grid(groups: [first, second], displays: [a: frame])
  }
  #expect(throws: MultiDisplayGlassLayoutError.duplicateDisplay(a)) {
    try MultiDisplayGlassLayoutPlanner.grid(groups: [first, first], displays: [a: frame])
  }
  #expect(throws: MultiDisplayGlassLayoutError.overlappingDisplays) {
    try MultiDisplayGlassLayoutPlanner.grid(
      groups: [first, second], displays: [a: frame, b: frame])
  }
}

@Test
func multiDisplayGridRejectsCrossGroupDuplicatesAndLockedTargets() {
  let a = UUID()
  let b = UUID()
  let id = GlassID()
  let frames = [
    a: GlassLayoutDisplay(x: -1000, y: 0, width: 1000, height: 800),
    b: GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 800),
  ]
  let first = MultiDisplayGlassLayoutGroup(
    displayID: a, targets: [.init(id: id)], columns: 1)
  let duplicate = MultiDisplayGlassLayoutGroup(
    displayID: b, targets: [.init(id: id)], columns: 1)
  #expect(throws: GlassLayoutPlanningError.duplicateTarget(id)) {
    try MultiDisplayGlassLayoutPlanner.grid(groups: [first, duplicate], displays: frames)
  }
  let lockedID = GlassID()
  let locked = MultiDisplayGlassLayoutGroup(
    displayID: b, targets: [.init(id: lockedID, isPositionLocked: true)], columns: 1)
  #expect(throws: GlassLayoutPlanningError.lockedTarget(lockedID)) {
    try MultiDisplayGlassLayoutPlanner.grid(groups: [first, locked], displays: frames)
  }
}

@Test
func multiDisplayGridBoundsTheCombinedTargetCount() {
  let a = UUID()
  let b = UUID()
  let frames = [
    a: GlassLayoutDisplay(x: -10000, y: 0, width: 10000, height: 10000),
    b: GlassLayoutDisplay(x: 0, y: 0, width: 10000, height: 10000),
  ]
  let first = MultiDisplayGlassLayoutGroup(
    displayID: a, targets: (0..<64).map { _ in .init(id: GlassID()) }, columns: 8)
  let second = MultiDisplayGlassLayoutGroup(
    displayID: b, targets: [.init(id: GlassID())], columns: 1)
  #expect(throws: GlassLayoutPlanningError.invalidTargetCount) {
    try MultiDisplayGlassLayoutPlanner.grid(groups: [first, second], displays: frames)
  }
}
