import Foundation

/// A caller-supplied panel geometry. Neighbor panels are never moved by this planner.
public struct MagneticGlassTarget: Hashable, Sendable {
  public let id: GlassID
  public let placement: GlassPlacement
  public let isPositionLocked: Bool

  public init(id: GlassID, placement: GlassPlacement, isPositionLocked: Bool = false) {
    self.id = id
    self.placement = placement
    self.isPositionLocked = isPositionLocked
  }
}

public enum MagneticGlassPlanningError: Error, Equatable, Sendable {
  case invalidGeometry
  case invalidThreshold
  case tooManyNeighbors
  case duplicateTarget(GlassID)
  case lockedTarget(GlassID)
}

/// Pure single-panel snap planning. No native window updates, persistence or permission grant.
/// Coordinates are global logical points. Only neighbors contained in the supplied display
/// may influence snapping. This is not a global collision avoidance algorithm.
public enum MagneticGlassLayoutPlanner {
  public static let maximumNeighbors = 63
  public static let maximumThreshold = 64.0
  private static let coordinateLimit = 1_000_000.0

  public static func snap(
    moving: MagneticGlassTarget,
    neighbors: [MagneticGlassTarget],
    display: GlassLayoutDisplay,
    threshold: Double = 12
  ) throws -> GlassPlacement {
    guard threshold.isFinite, threshold >= 0, threshold <= maximumThreshold else {
      throw MagneticGlassPlanningError.invalidThreshold
    }
    guard neighbors.count <= maximumNeighbors else {
      throw MagneticGlassPlanningError.tooManyNeighbors
    }
    guard !moving.isPositionLocked else {
      throw MagneticGlassPlanningError.lockedTarget(moving.id)
    }
    guard valid([display.x, display.y, display.width, display.height]),
      display.width > 0, display.height > 0,
      valid(moving.placement), contains(moving.placement, in: display)
    else {
      throw MagneticGlassPlanningError.invalidGeometry
    }

    let p = moving.placement
    var seen: Set<GlassID> = [moving.id]
    var xs = [p.x]
    var ys = [p.y]
    for neighbor in neighbors {
      guard seen.insert(neighbor.id).inserted else {
        throw MagneticGlassPlanningError.duplicateTarget(neighbor.id)
      }
      let n = neighbor.placement
      guard valid(n) else {
        throw MagneticGlassPlanningError.invalidGeometry
      }
      guard contains(n, in: display) else {
        continue
      }
      // Require an actual overlap on the perpendicular axis. Edge contact alone
      // is not sufficient. Both axes use the original proposed rectangle.
      if overlaps(p.y, p.y + p.height, n.y, n.y + n.height) {
        xs += [n.x, n.x + n.width, n.x - p.width, n.x + n.width - p.width]
      }
      if overlaps(p.x, p.x + p.width, n.x, n.x + n.width) {
        ys += [n.y, n.y + n.height, n.y - p.height, n.y + n.height - p.height]
      }
    }

    let x = nearest(
      xs, origin: p.x, lower: display.x, upper: display.x + display.width - p.width,
      threshold: threshold)
    let y = nearest(
      ys, origin: p.y, lower: display.y, upper: display.y + display.height - p.height,
      threshold: threshold)
    // The existing display hint and size are preserved. Caller must revalidate the
    // full layout/revision/topology before applying any candidate.
    return try GlassPlacement(
      x: x, y: y, width: p.width, height: p.height, displayHint: p.displayHint)
  }

  private static func valid(_ values: [Double]) -> Bool {
    values.allSatisfy { $0.isFinite && abs($0) <= coordinateLimit }
  }

  private static func valid(_ placement: GlassPlacement) -> Bool {
    valid([placement.x, placement.y, placement.width, placement.height])
      && placement.width >= GlassPlacement.minimumWidth
      && placement.height >= GlassPlacement.minimumHeight
  }

  private static func contains(_ p: GlassPlacement, in d: GlassLayoutDisplay) -> Bool {
    p.x >= d.x && p.y >= d.y && p.x + p.width <= d.x + d.width
      && p.y + p.height <= d.y + d.height
  }

  private static func overlaps(_ a: Double, _ b: Double, _ c: Double, _ d: Double) -> Bool {
    max(a, c) < min(b, d)
  }

  private static func nearest(
    _ candidates: [Double], origin: Double, lower: Double, upper: Double, threshold: Double
  ) -> Double {
    // Keep an already aligned edge in place. The origin fallback is considered only
    // when no actual edge falls within the threshold.
    let edges = candidates.dropFirst().filter {
      $0 >= lower && $0 <= upper && abs($0 - origin) <= threshold
    }
    return edges.min {
      let lhs = abs($0 - origin)
      let rhs = abs($1 - origin)
      return lhs == rhs ? $0 < $1 : lhs < rhs
    } ?? origin
  }
}
