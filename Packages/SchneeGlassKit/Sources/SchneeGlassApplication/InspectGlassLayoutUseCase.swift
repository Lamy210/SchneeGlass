import Foundation
import SchneeGlassDomain

/// Versioned, read-only output for future CLI/MCP adapters. Never serializes
/// GlassConfiguration, FolderSource, display names or security-scoped bookmarks.
public struct GlassLayoutInspection: Codable, Equatable, Sendable {
  public struct Rect: Codable, Equatable, Sendable {
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double
  }

  public struct Item: Codable, Equatable, Sendable {
    public let id: UUID
    public let frame: Rect
    public let isPositionLocked: Bool
  }

  public let schemaVersion: Int
  public let coordinateSpace: String
  public let unit: String
  public let revision: String
  public let topologyRevision: String
  public let visibleFrame: Rect
  public let glasses: [Item]
}

public enum InspectGlassLayoutError: Error, Equatable, Sendable {
  case invalidDisplay
  case invalidTargetState
  case resultLimitExceeded
}

/// Pure projection of an authoritative snapshot. The caller, not a client
/// request, supplies the set of IDs granted by a future authorization layer.
/// No operating-system discovery, configuration reads, or mutations occur here.
public enum InspectGlassLayoutUseCase {
  public static let maximumItems = 256

  public static func execute(
    snapshot: GlassLayoutSnapshot,
    grantedIDs: Set<GlassID>
  ) throws -> GlassLayoutInspection {
    let display = snapshot.display
    let displayValues = [display.x, display.y, display.width, display.height]
    guard displayValues.allSatisfy(\.isFinite),
      display.width > 0, display.height > 0,
      (display.x + display.width).isFinite,
      (display.y + display.height).isFinite
    else {
      throw InspectGlassLayoutError.invalidDisplay
    }

    let visibleIDs = grantedIDs.intersection(snapshot.glasses.keys)
    guard visibleIDs.count <= maximumItems else {
      throw InspectGlassLayoutError.resultLimitExceeded
    }
    let sortedIDs = visibleIDs.sorted { $0.rawValue.uuidString < $1.rawValue.uuidString }
    let items = try sortedIDs.map { id in
      guard let state = snapshot.glasses[id], state.id == id else {
        throw InspectGlassLayoutError.invalidTargetState
      }
      let p = state.placement
      let x = p.x - display.x
      let y = display.y + display.height - p.y - p.height
      let values = [x, y, p.width, p.height]
      guard values.allSatisfy(\.isFinite),
        p.width >= GlassPlacement.minimumWidth,
        p.height >= GlassPlacement.minimumHeight
      else {
        throw InspectGlassLayoutError.invalidTargetState
      }
      // Off-screen coordinates are intentionally preserved, not clamped.
      return GlassLayoutInspection.Item(
        id: id.rawValue,
        frame: .init(x: x, y: y, width: p.width, height: p.height),
        isPositionLocked: state.isPositionLocked
      )
    }

    return GlassLayoutInspection(
      schemaVersion: 1,
      coordinateSpace: "display_visible_frame_top_left",
      unit: "logical_point",
      revision: String(snapshot.revision),
      topologyRevision: String(snapshot.topologyRevision),
      visibleFrame: .init(x: 0, y: 0, width: display.width, height: display.height),
      glasses: items
    )
  }
}
