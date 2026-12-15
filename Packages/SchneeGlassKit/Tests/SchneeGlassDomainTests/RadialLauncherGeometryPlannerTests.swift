import Foundation
import SchneeGlassDomain
import Testing

private let radialDisplay = GlassLayoutDisplay(x: -500, y: -400, width: 1000, height: 800)
private let allRadialSlots = Set(0..<RadialLauncherGeometryPlanner.slotCount)

private func radialGeometry() throws -> RadialLauncherGeometry {
  let layout = try RadialLauncherGeometryPlanner.plan(
    anchor: RadialLauncherPoint(x: 0, y: 0), display: radialDisplay)
  guard case .ring(let geometry) = layout else {
    throw RadialLauncherGeometryError.invalidGeometry
  }
  return geometry
}

private func radialPoint(angle: Double, distance: Double) -> RadialLauncherPoint {
  let radians = angle * Double.pi / 180
  return RadialLauncherPoint(x: sin(radians) * distance, y: cos(radians) * distance)
}

@Test
func radialPlannerClampsCenterOnNegativeCoordinateDisplay() throws {
  let display = GlassLayoutDisplay(x: -1200, y: -400, width: 800, height: 600)
  let layout = try RadialLauncherGeometryPlanner.plan(
    anchor: RadialLauncherPoint(x: -1199, y: 199), display: display)
  guard case .ring(let geometry) = layout else {
    Issue.record("Expected ring geometry")
    return
  }
  #expect(geometry.center == RadialLauncherPoint(x: -1080, y: 80))
  let selected = try RadialLauncherGeometryPlanner.selectedSlot(
    at: RadialLauncherPoint(x: -1080, y: 140), geometry: geometry,
    enabledSlots: allRadialSlots)
  #expect(selected == 0)
}

@Test
func radialPlannerUsesListFallbackOnlyWhenRingDoesNotFit() throws {
  let small = GlassLayoutDisplay(x: 0, y: 0, width: 239, height: 600)
  let anchor = RadialLauncherPoint(x: 0, y: 0)
  let fallback = try RadialLauncherGeometryPlanner.plan(anchor: anchor, display: small)
  #expect(fallback == .listFallback)
  let exact = GlassLayoutDisplay(x: 0, y: 0, width: 240, height: 240)
  let layout = try RadialLauncherGeometryPlanner.plan(anchor: anchor, display: exact)
  guard case .ring(let geometry) = layout else {
    Issue.record("Expected ring for exact fit")
    return
  }
  #expect(geometry.center == RadialLauncherPoint(x: 120, y: 120))
}

@Test
func radialPlannerSelectsEightClockwisePositions() throws {
  let geometry = try radialGeometry()
  for slot in 0..<8 {
    let selected = try RadialLauncherGeometryPlanner.selectedSlot(
      at: radialPoint(angle: Double(slot) * 45, distance: 60),
      geometry: geometry, enabledSlots: allRadialSlots)
    #expect(selected == slot)
  }
}

@Test
func radialPlannerBreaksAngularTiesAndHandlesWrap() throws {
  let geometry = try radialGeometry()
  for slot in 0..<8 {
    let selected = try RadialLauncherGeometryPlanner.selectedSlot(
      at: radialPoint(angle: Double(slot) * 45 + 22.5, distance: 60),
      geometry: geometry, enabledSlots: allRadialSlots)
    #expect(selected == min(slot, (slot + 1) % 8))
  }
  for angle in [359.0, 0.0, 1.0] {
    let selected = try RadialLauncherGeometryPlanner.selectedSlot(
      at: radialPoint(angle: angle, distance: 60),
      geometry: geometry, enabledSlots: allRadialSlots)
    #expect(selected == 0)
  }
}

@Test
func radialPlannerHonorsDeadZoneOuterRadiusAndDisabledSlots() throws {
  let geometry = try radialGeometry()
  for distance in [0.0, 23.9, 120.1] {
    let selected = try RadialLauncherGeometryPlanner.selectedSlot(
      at: RadialLauncherPoint(x: 0, y: distance), geometry: geometry,
      enabledSlots: allRadialSlots)
    #expect(selected == nil)
  }
  for distance in [24.0, 120.0] {
    let selected = try RadialLauncherGeometryPlanner.selectedSlot(
      at: RadialLauncherPoint(x: 0, y: distance), geometry: geometry,
      enabledSlots: allRadialSlots)
    #expect(selected == 0)
  }
  let disabled = try RadialLauncherGeometryPlanner.selectedSlot(
    at: RadialLauncherPoint(x: 0, y: 60), geometry: geometry,
    enabledSlots: [1, 7])
  #expect(disabled == nil)
  let empty = try RadialLauncherGeometryPlanner.selectedSlot(
    at: RadialLauncherPoint(x: 0, y: 60), geometry: geometry,
    enabledSlots: [])
  #expect(empty == nil)
}

@Test
func radialPlannerRejectsNonfiniteAndOutOfRangeInputs() throws {
  let anchor = RadialLauncherPoint(x: 0, y: 0)
  for invalid in [Double.nan, .infinity, -.infinity, 1_000_001] {
    #expect(throws: RadialLauncherGeometryError.invalidGeometry) {
      try RadialLauncherGeometryPlanner.plan(
        anchor: RadialLauncherPoint(x: invalid, y: 0), display: radialDisplay)
    }
    #expect(throws: RadialLauncherGeometryError.invalidGeometry) {
      try RadialLauncherGeometryPlanner.plan(
        anchor: anchor, display: radialDisplay, outerRadius: invalid)
    }
  }
  for invalid in [0.0, -1.0, 24.0] {
    #expect(throws: RadialLauncherGeometryError.invalidGeometry) {
      try RadialLauncherGeometryPlanner.plan(
        anchor: anchor, display: radialDisplay, outerRadius: invalid)
    }
  }
  let invalidDisplays = [
    GlassLayoutDisplay(x: 0, y: 0, width: -1, height: 100),
    GlassLayoutDisplay(x: 0, y: 0, width: .infinity, height: 100),
    GlassLayoutDisplay(x: 999_999, y: 0, width: 500, height: 500),
    GlassLayoutDisplay(x: 0, y: 999_999, width: 500, height: 500),
  ]
  for display in invalidDisplays {
    #expect(throws: RadialLauncherGeometryError.invalidGeometry) {
      try RadialLauncherGeometryPlanner.plan(anchor: anchor, display: display)
    }
  }
  #expect(throws: RadialLauncherGeometryError.invalidGeometry) {
    try RadialLauncherGeometryPlanner.plan(
      anchor: anchor, display: radialDisplay, innerRadius: 0.5)
  }
  let geometry = try radialGeometry()
  #expect(throws: RadialLauncherGeometryError.invalidGeometry) {
    try RadialLauncherGeometryPlanner.selectedSlot(
      at: RadialLauncherPoint(x: .nan, y: 60), geometry: geometry,
      enabledSlots: allRadialSlots)
  }
  #expect(throws: RadialLauncherGeometryError.invalidSlot) {
    try RadialLauncherGeometryPlanner.selectedSlot(
      at: anchor, geometry: geometry, enabledSlots: [-1, 8])
  }
}
