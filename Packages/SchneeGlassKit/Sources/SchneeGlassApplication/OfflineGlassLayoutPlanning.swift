import Foundation
import SchneeGlassDomain

public struct OfflineGlassLayoutRequest: Decodable, Sendable {
  public let inspection: GlassLayoutInspection
  public let targetIDs: [UUID]
  public let columns: Int
  public let margin: Double?
  public let gap: Double?
}

public struct OfflineGlassLayoutPlan: Encodable, Sendable {
  public struct Change: Encodable, Sendable {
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
      source.glasses.count <= InspectGlassLayoutUseCase.maximumItems
    else {
      throw OfflineGlassLayoutError.malformedInspection
    }
    guard !request.targetIDs.isEmpty,
      request.targetIDs.count <= SemanticGlassLayoutPlanner.maximumTargets
    else {
      throw GlassLayoutPlanningError.invalidTargetCount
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
}
