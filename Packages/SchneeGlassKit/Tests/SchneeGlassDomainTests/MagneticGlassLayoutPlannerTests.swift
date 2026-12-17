import SchneeGlassDomain
import Testing

private func magneticTarget(
  x: Double, y: Double, locked: Bool = false
) throws -> MagneticGlassTarget {
  MagneticGlassTarget(
    id: GlassID(),
    placement: try GlassPlacement(x: x, y: y, width: 240, height: 160),
    isPositionLocked: locked)
}

@Test
func magneticSnapUsesClosestEdgeAndPreservesSize() throws {
  let moving = try magneticTarget(x: 245, y: 20)
  let anchor = try magneticTarget(x: 0, y: 20, locked: true)
  let display = GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 800)
  let result = try MagneticGlassLayoutPlanner.snap(
    moving: moving, neighbors: [anchor], display: display)
  #expect(result.x == 240)
  #expect(result.y == 20)
  #expect(result.width == moving.placement.width)
  #expect(result.height == moving.placement.height)
}

@Test
func magneticSnapTieBreakIsIndependentOfNeighborOrder() throws {
  let moving = try magneticTarget(x: 250, y: 10)
  let left = try magneticTarget(x: 0, y: 10)
  let right = try magneticTarget(x: 500, y: 10)
  let display = GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 800)
  let first = try MagneticGlassLayoutPlanner.snap(
    moving: moving, neighbors: [left, right], display: display)
  let second = try MagneticGlassLayoutPlanner.snap(
    moving: moving, neighbors: [right, left], display: display)
  #expect(first == second)
  #expect(first.x == 240)
}

@Test
func magneticSnapIgnoresDistantAndOtherDisplayPanels() throws {
  let moving = try magneticTarget(x: -750, y: 50)
  let distant = try magneticTarget(x: -990, y: 400)
  let other = try magneticTarget(x: -1230, y: 50)
  let display = GlassLayoutDisplay(x: -1000, y: 0, width: 1000, height: 800)
  let result = try MagneticGlassLayoutPlanner.snap(
    moving: moving, neighbors: [distant, other], display: display)
  #expect(result == moving.placement)
}

@Test
func magneticSnapRejectsInvalidInputAndLockedMovingPanel() throws {
  let moving = try magneticTarget(x: 10, y: 10, locked: true)
  let display = GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 800)
  #expect(throws: MagneticGlassPlanningError.lockedTarget(moving.id)) {
    try MagneticGlassLayoutPlanner.snap(moving: moving, neighbors: [], display: display)
  }
  let unlocked = try magneticTarget(x: 10, y: 10)
  #expect(throws: MagneticGlassPlanningError.duplicateTarget(unlocked.id)) {
    try MagneticGlassLayoutPlanner.snap(moving: unlocked, neighbors: [unlocked], display: display)
  }
  #expect(throws: MagneticGlassPlanningError.invalidThreshold) {
    try MagneticGlassLayoutPlanner.snap(
      moving: unlocked, neighbors: [], display: display, threshold: .nan)
  }
  let invalid = try magneticTarget(x: .infinity, y: 10)
  #expect(throws: MagneticGlassPlanningError.invalidGeometry) {
    try MagneticGlassLayoutPlanner.snap(moving: invalid, neighbors: [], display: display)
  }
}

@Test
func magneticSnapDoesNotMoveOutsideDisplay() throws {
  let moving = try magneticTarget(x: 5, y: 10)
  let anchor = try magneticTarget(x: 239, y: 10)
  let display = GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 800)
  let result = try MagneticGlassLayoutPlanner.snap(
    moving: moving, neighbors: [anchor], display: display)
  #expect(result.x == 5)
  #expect(result.y == 10)
}
