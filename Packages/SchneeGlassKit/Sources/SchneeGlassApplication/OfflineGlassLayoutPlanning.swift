import Foundation
import SchneeGlassDomain

public struct OfflineGlassLayoutRequest: Decodable, Sendable {
  public let inspection: GlassLayoutInspection
  public let targetIDs: [UUID]
  public let columns: Int
  public let margin: Double?
  public let gap: Double?
}

public struct OfflineExplicitLayoutRequest: Decodable, Sendable {
  public struct Target: Codable, Sendable {
    public let id: UUID
    public let frame: GlassLayoutInspection.Rect
  }

  public let inspection: GlassLayoutInspection
  public let targets: [Target]
}

public struct OfflineGlassLayoutPlan: Codable, Sendable {
  public struct Change: Codable, Sendable {
    public let id: UUID
    public let before: GlassLayoutInspection.Rect
    public let after: GlassLayoutInspection.Rect
  }

  public let schemaVersion: Int
  public let coordinateSpace: String
  public let unit: String
  public let revision: String
  public let topologyRevision: String
  public let changes: [Change]
}

public enum OfflineGlassLayoutError: Error, Equatable, Sendable {
  case unsupportedInspection
  case malformedInspection
  case unknownTarget
}

public enum OfflineGlassLayoutPlanning {
  /// The input is untrusted, explicitly supplied JSON; it is never authority to apply changes.
  public static func plan(_ request: OfflineGlassLayoutRequest) throws -> OfflineGlassLayoutPlan {
    let source = request.inspection
    let frame = source.visibleFrame
    guard !request.targetIDs.isEmpty,
      request.targetIDs.count <= ImportedGlassLayoutPlanning.maximumChanges
    else {
      throw GlassLayoutPlanningError.invalidTargetCount
    }
    let items = try validatedItems(source)
    let targets = try request.targetIDs.map { id in
      guard let item = items[id] else {
        throw OfflineGlassLayoutError.unknownTarget
      }
      return GlassLayoutTarget(
        id: GlassID(rawValue: id), isPositionLocked: item.isPositionLocked)
    }
    let layout = try SemanticGlassLayoutPlanner.grid(
      targets: targets,
      display: GlassLayoutDisplay(x: 0, y: 0, width: frame.width, height: frame.height),
      columns: request.columns,
      margin: request.margin ?? 12,
      gap: request.gap ?? 8
    )
    let changes = try layout.map { item in
      let id = item.id.rawValue
      guard let old = items[id] else {
        throw OfflineGlassLayoutError.unknownTarget
      }
      let p = item.placement
      return OfflineGlassLayoutPlan.Change(
        id: id, before: old.frame,
        after: .init(x: p.x, y: frame.height - p.y - p.height, width: p.width, height: p.height))
    }
    return OfflineGlassLayoutPlan(
      schemaVersion: 1,
      coordinateSpace: source.coordinateSpace,
      unit: source.unit,
      revision: source.revision,
      topologyRevision: source.topologyRevision,
      changes: changes
    )
  }

  /// Build a portable proposal, never an authorization. Limit to the number
  /// of changes accepted by the native confirmation and import flow.
  public static func planExplicit(
    _ request: OfflineExplicitLayoutRequest
  ) throws -> OfflineGlassLayoutPlan {
    let source = request.inspection
    guard !request.targets.isEmpty,
      request.targets.count <= ImportedGlassLayoutPlanning.maximumChanges
    else {
      throw GlassLayoutPlanningError.invalidTargetCount
    }
    let items = try validatedItems(source)
    let frame = source.visibleFrame
    var seen: Set<UUID> = []
    let changes = try request.targets.map { target in
      let id = GlassID(rawValue: target.id)
      guard seen.insert(target.id).inserted else {
        throw GlassLayoutPlanningError.duplicateTarget(id)
      }
      guard let item = items[target.id] else {
        throw OfflineGlassLayoutError.unknownTarget
      }
      guard !item.isPositionLocked else {
        throw GlassLayoutPlanningError.lockedTarget(id)
      }
      let r = target.frame
      guard [r.x, r.y, r.width, r.height].allSatisfy(\.isFinite),
        r.x >= 0, r.y >= 0,
        r.width >= GlassPlacement.minimumWidth, r.height >= GlassPlacement.minimumHeight,
        r.width <= frame.width, r.height <= frame.height,
        r.x <= frame.width - r.width, r.y <= frame.height - r.height
      else {
        throw GlassLayoutPlanningError.insufficientSpace
      }
      return OfflineGlassLayoutPlan.Change(id: target.id, before: item.frame, after: r)
    }
    return OfflineGlassLayoutPlan(
      schemaVersion: 1,
      coordinateSpace: source.coordinateSpace,
      unit: source.unit,
      revision: source.revision,
      topologyRevision: source.topologyRevision,
      changes: changes
    )
  }

  private static func validatedItems(
    _ source: GlassLayoutInspection
  ) throws -> [UUID: GlassLayoutInspection.Item] {
    guard source.schemaVersion == 1,
      source.coordinateSpace == "display_visible_frame_top_left",
      source.unit == "logical_point",
      UInt64(source.revision) != nil,
      UInt64(source.topologyRevision) != nil
    else {
      throw OfflineGlassLayoutError.unsupportedInspection
    }
    let frame = source.visibleFrame
    guard frame.x == 0, frame.y == 0,
      frame.width.isFinite, frame.height.isFinite,
      frame.width > 0, frame.height > 0,
      frame.width <= 1_000_000, frame.height <= 1_000_000,
      source.glasses.count <= InspectGlassLayoutUseCase.maximumItems
    else {
      throw OfflineGlassLayoutError.malformedInspection
    }

    var items: [UUID: GlassLayoutInspection.Item] = [:]
    for item in source.glasses {
      let r = item.frame
      guard [r.x, r.y, r.width, r.height].allSatisfy(\.isFinite),
        r.width >= GlassPlacement.minimumWidth, r.height >= GlassPlacement.minimumHeight,
        items.updateValue(item, forKey: item.id) == nil
      else {
        throw OfflineGlassLayoutError.malformedInspection
      }
    }
    return items
  }
}
