import Foundation

/// A point in AppKit global logical coordinates (positive y is north).
public struct RadialLauncherPoint: Hashable, Sendable {
  public let x: Double
  public let y: Double

  public init(x: Double, y: Double) {
    self.x = x
    self.y = y
  }
}

public enum RadialLauncherGeometryError: Error, Equatable, Sendable {
  case invalidGeometry
  case invalidSlot
}

/// A pure candidate. It is neither a native panel nor permission to dispatch an action.
public struct RadialLauncherGeometry: Equatable, Sendable {
  public let center: RadialLauncherPoint
  public let innerRadius: Double
  public let outerRadius: Double

  fileprivate init(center: RadialLauncherPoint, innerRadius: Double, outerRadius: Double) {
    self.center = center
    self.innerRadius = innerRadius
    self.outerRadius = outerRadius
  }
}

public enum RadialLauncherLayout: Equatable, Sendable {
  case ring(RadialLauncherGeometry)
  case listFallback
}

/// Pure, fixed eight-position geometry. The caller owns display selection, coordinate
/// conversion, revision checking, authorization, event delivery and actual rendering.
/// Gesture hysteresis and action dispatch are deliberately outside this planner.
public enum RadialLauncherGeometryPlanner {
  public static let slotCount = 8
  private static let coordinateLimit = 1_000_000.0
  // Only normalize floating-point roundoff at a mathematical angle boundary.
  private static let angleTieTolerance = 1e-9

  public static func plan(
    anchor: RadialLauncherPoint,
    display: GlassLayoutDisplay,
    innerRadius: Double = 24,
    outerRadius: Double = 120
  ) throws -> RadialLauncherLayout {
    guard
      valid([anchor.x, anchor.y, display.x, display.y, display.width, display.height]),
      display.width > 0, display.height > 0,
      valid([display.x + display.width, display.y + display.height]),
      valid([innerRadius, outerRadius]), innerRadius >= 1, innerRadius < outerRadius
    else {
      throw RadialLauncherGeometryError.invalidGeometry
    }
    guard display.width >= 2 * outerRadius, display.height >= 2 * outerRadius else {
      return .listFallback
    }

    let x = min(max(anchor.x, display.x + outerRadius), display.x + display.width - outerRadius)
    let y = min(max(anchor.y, display.y + outerRadius), display.y + display.height - outerRadius)
    return .ring(
      RadialLauncherGeometry(
        center: RadialLauncherPoint(x: x, y: y),
        innerRadius: innerRadius, outerRadius: outerRadius))
  }

  /// Selects a physical slot, not an Action ID. Slot zero is north; indices increase
  /// clockwise. Missing and disabled slots remain empty instead of snapping to a neighbor.
  /// Inner and outer radius boundaries are included; the dead zone is not.
  public static func selectedSlot(
    at point: RadialLauncherPoint,
    geometry: RadialLauncherGeometry,
    enabledSlots: Set<Int>
  ) throws -> Int? {
    guard enabledSlots.count <= slotCount,
      enabledSlots.allSatisfy({ (0..<slotCount).contains($0) })
    else {
      throw RadialLauncherGeometryError.invalidSlot
    }
    guard valid([point.x, point.y]) else {
      throw RadialLauncherGeometryError.invalidGeometry
    }

    let dx = point.x - geometry.center.x
    let dy = point.y - geometry.center.y
    let distance = hypot(dx, dy)
    guard distance >= geometry.innerRadius, distance <= geometry.outerRadius else {
      return nil
    }

    let rawAngle = atan2(dx, dy) * 180 / Double.pi
    let angle = rawAngle < 0 ? rawAngle + 360 : rawAngle
    let spacing = 360.0 / Double(slotCount)
    let scaled = angle / spacing
    let lower = Int(floor(scaled)) % slotCount
    let upper = (lower + 1) % slotCount
    let fraction = scaled - floor(scaled)
    let index: Int
    if abs(fraction - 0.5) * spacing <= angleTieTolerance {
      index = min(lower, upper)
    } else {
      index = fraction < 0.5 ? lower : upper
    }
    return enabledSlots.contains(index) ? index : nil
  }

  private static func valid(_ values: [Double]) -> Bool {
    values.allSatisfy { $0.isFinite && abs($0) <= coordinateLimit }
  }
}
