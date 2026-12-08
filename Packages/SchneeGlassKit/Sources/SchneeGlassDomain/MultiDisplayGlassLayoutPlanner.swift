import Foundation

public enum MultiDisplayGlassLayoutError: Error, Equatable, Sendable {
  case invalidGroupCount
  case unknownDisplay(UUID)
  case duplicateDisplay(UUID)
  case overlappingDisplays
}

/// IDs are supplied by the caller's trusted topology snapshot, not discovered
/// by this planner. They must be treated as session-scoped by any future adapter.
public struct MultiDisplayGlassLayoutGroup: Sendable {
  public let displayID: UUID
  public let targets: [GlassLayoutTarget]
  public let columns: Int
  public let margin: Double
  public let gap: Double

  public init(
    displayID: UUID, targets: [GlassLayoutTarget], columns: Int,
    margin: Double = 12, gap: Double = 8
  ) {
    self.displayID = displayID
    self.targets = targets
    self.columns = columns
    self.margin = margin
    self.gap = gap
  }
}

public struct MultiDisplayPlannedGlassLayout: Equatable, Sendable {
  public let displayID: UUID
  public let layout: PlannedGlassLayout
}

/// Pure grouped grid planning. No window access, authorization, persistence,
/// topology discovery or apply. All selected groups must be feasible.
public enum MultiDisplayGlassLayoutPlanner {
  public static let maximumGroups = 16

  public static func grid(
    groups: [MultiDisplayGlassLayoutGroup],
    displays: [UUID: GlassLayoutDisplay]
  ) throws -> [MultiDisplayPlannedGlassLayout] {
    guard !groups.isEmpty, groups.count <= maximumGroups else {
      throw MultiDisplayGlassLayoutError.invalidGroupCount
    }
    var seenDisplays: Set<UUID> = []
    var seenTargets: Set<GlassID> = []
    var frames: [GlassLayoutDisplay] = []
    var result: [MultiDisplayPlannedGlassLayout] = []
    for group in groups {
      guard seenDisplays.insert(group.displayID).inserted else {
        throw MultiDisplayGlassLayoutError.duplicateDisplay(group.displayID)
      }
      guard let display = displays[group.displayID] else {
        throw MultiDisplayGlassLayoutError.unknownDisplay(group.displayID)
      }
      guard group.targets.count <= SemanticGlassLayoutPlanner.maximumTargets - result.count else {
        throw GlassLayoutPlanningError.invalidTargetCount
      }
      for target in group.targets {
        guard seenTargets.insert(target.id).inserted else {
          throw GlassLayoutPlanningError.duplicateTarget(target.id)
        }
      }
      let planned = try SemanticGlassLayoutPlanner.grid(
        targets: group.targets, display: display, columns: group.columns,
        margin: group.margin, gap: group.gap)
      // Mirrored or overlapping selected visible frames are ambiguous for
      // independent groups; reject rather than promise global non-overlap.
      guard !frames.contains(where: { overlaps($0, display) }) else {
        throw MultiDisplayGlassLayoutError.overlappingDisplays
      }
      frames.append(display)
      result.append(
        contentsOf: planned.map {
          MultiDisplayPlannedGlassLayout(displayID: group.displayID, layout: $0)
        })
    }
    return result
  }

  private static func overlaps(_ a: GlassLayoutDisplay, _ b: GlassLayoutDisplay) -> Bool {
    a.x < b.x + b.width && b.x < a.x + a.width
      && a.y < b.y + b.height && b.y < a.y + a.height
  }
}
