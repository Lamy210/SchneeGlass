/// Trusted app-owned placement state, without folder paths or access bookmarks.
public struct GlassLayoutState: Hashable, Sendable {
  public let id: GlassID
  public let placement: GlassPlacement
  public let isPositionLocked: Bool

  public init(id: GlassID, placement: GlassPlacement, isPositionLocked: Bool) {
    self.id = id
    self.placement = placement
    self.isPositionLocked = isPositionLocked
  }
}

/// Capture from the authoritative window/placement owner, not from an external client.
public struct GlassLayoutSnapshot: Sendable {
  public let revision: UInt64
  public let topologyRevision: UInt64
  public let display: GlassLayoutDisplay
  public let glasses: [GlassID: GlassLayoutState]

  public init(
    revision: UInt64,
    topologyRevision: UInt64,
    display: GlassLayoutDisplay,
    glasses: [GlassID: GlassLayoutState]
  ) {
    self.revision = revision
    self.topologyRevision = topologyRevision
    self.display = display
    self.glasses = glasses
  }
}

public enum GlassLayoutPreviewError: Error, Equatable, Sendable {
  case unknownTarget(GlassID)
  case invalidTargetState(GlassID)
  case staleRevision
  case staleTopology
  case changedTarget(GlassID)
}

/// A computed, non-mutating change proposal. It is not an authorization token.
/// The application must serialize revalidation and apply, and enforce permissions,
/// expiry, replay protection, busy state, persistence and recovery independently.
public struct GlassLayoutPreview: Sendable {
  public let revision: UInt64
  public let topologyRevision: UInt64
  public let before: [GlassLayoutState]
  public let after: [PlannedGlassLayout]
  private let display: GlassLayoutDisplay

  private init(
    snapshot: GlassLayoutSnapshot,
    before: [GlassLayoutState],
    after: [PlannedGlassLayout]
  ) {
    revision = snapshot.revision
    topologyRevision = snapshot.topologyRevision
    display = snapshot.display
    self.before = before
    self.after = after
  }

  public static func grid(
    targetIDs: [GlassID],
    snapshot: GlassLayoutSnapshot,
    columns: Int,
    margin: Double = 12,
    gap: Double = 8
  ) throws -> GlassLayoutPreview {
    guard !targetIDs.isEmpty, targetIDs.count <= SemanticGlassLayoutPlanner.maximumTargets else {
      throw GlassLayoutPlanningError.invalidTargetCount
    }
    let before = try targetIDs.map { id in
      guard let state = snapshot.glasses[id] else {
        throw GlassLayoutPreviewError.unknownTarget(id)
      }
      let p = state.placement
      guard state.id == id, [p.x, p.y, p.width, p.height].allSatisfy(\.isFinite) else {
        throw GlassLayoutPreviewError.invalidTargetState(id)
      }
      return state
    }
    let after = try SemanticGlassLayoutPlanner.grid(
      targets: before.map { GlassLayoutTarget(id: $0.id, isPositionLocked: $0.isPositionLocked) },
      display: snapshot.display,
      columns: columns,
      margin: margin,
      gap: gap
    )
    return GlassLayoutPreview(snapshot: snapshot, before: before, after: after)
  }

  /// Validates an explicit, single-display proposal using authoritative current state.
  /// All targets must be unlocked and contained within the selected usable display.
  /// Non-target panels are deliberately not moved; overlap with them is allowed.
  public static func explicit(
    placements: [(GlassID, GlassPlacement)], snapshot: GlassLayoutSnapshot
  ) throws -> GlassLayoutPreview {
    guard !placements.isEmpty, placements.count <= SemanticGlassLayoutPlanner.maximumTargets else {
      throw GlassLayoutPlanningError.invalidTargetCount
    }
    let display = snapshot.display
    let values = [display.x, display.y, display.width, display.height]
    guard values.allSatisfy({ $0.isFinite && abs($0) <= 1_000_000 }),
      display.width > 0, display.height > 0
    else {
      throw GlassLayoutPlanningError.invalidDisplay
    }

    var before: [GlassLayoutState] = []
    var after: [PlannedGlassLayout] = []
    var seen: Set<GlassID> = []
    for (id, placement) in placements {
      guard seen.insert(id).inserted else {
        throw GlassLayoutPlanningError.duplicateTarget(id)
      }
      guard let state = snapshot.glasses[id], state.id == id else {
        throw GlassLayoutPreviewError.unknownTarget(id)
      }
      guard !state.isPositionLocked else {
        throw GlassLayoutPlanningError.lockedTarget(id)
      }
      let current = state.placement
      guard [current.x, current.y, current.width, current.height].allSatisfy(\.isFinite) else {
        throw GlassLayoutPreviewError.invalidTargetState(id)
      }
      guard
        [placement.x, placement.y, placement.width, placement.height].allSatisfy(\.isFinite),
        placement.width >= GlassPlacement.minimumWidth,
        placement.height >= GlassPlacement.minimumHeight,
        placement.x >= display.x, placement.y >= display.y,
        placement.x + placement.width <= display.x + display.width,
        placement.y + placement.height <= display.y + display.height,
        placement.displayHint == display.displayHint
      else {
        throw GlassLayoutPlanningError.insufficientSpace
      }
      before.append(state)
      after.append(PlannedGlassLayout(id: id, placement: placement))
    }
    return GlassLayoutPreview(snapshot: snapshot, before: before, after: after)
  }

  /// Builds a one-step inverse only while the original result is still current.
  /// Unrelated changes are not reversed. The application must authorize the inverse
  /// and perform the same commit and read-back checks as any other layout.
  public func inverse(snapshot: GlassLayoutSnapshot) throws -> GlassLayoutPreview {
    guard topologyRevision == snapshot.topologyRevision, display == snapshot.display else {
      throw GlassLayoutPreviewError.staleTopology
    }
    let current = try after.map { item in
      guard let state = snapshot.glasses[item.id],
        state.id == item.id, state.placement == item.placement, !state.isPositionLocked
      else {
        throw GlassLayoutPreviewError.changedTarget(item.id)
      }
      return state
    }
    let restored = before.map { PlannedGlassLayout(id: $0.id, placement: $0.placement) }
    return GlassLayoutPreview(snapshot: snapshot, before: current, after: restored)
  }

  /// Recheck against a newly captured authoritative snapshot.
  /// A successful result is still only a precondition check, not a committed change.
  public func revalidate(against current: GlassLayoutSnapshot) throws {
    guard revision == current.revision else {
      throw GlassLayoutPreviewError.staleRevision
    }
    guard topologyRevision == current.topologyRevision, display == current.display else {
      throw GlassLayoutPreviewError.staleTopology
    }
    for state in before {
      guard current.glasses[state.id] == state else {
        throw GlassLayoutPreviewError.changedTarget(state.id)
      }
    }
  }
}
