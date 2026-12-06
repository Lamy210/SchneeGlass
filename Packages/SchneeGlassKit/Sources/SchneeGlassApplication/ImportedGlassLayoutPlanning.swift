import Foundation
import SchneeGlassDomain

public enum ImportedGlassLayoutError: Error, Equatable, Sendable {
  case invalidInput
  case unsupportedPlan
  case stalePlan
  case changedTarget
}

/// Untrusted clipboard data proposes geometry only. The authoritative snapshot
/// and all identity/lock checks come from the running app, never the clipboard.
public enum ImportedGlassLayoutPlanning {
  public static let maximumBytes = 65_536
  public static let maximumChanges = 8

  public static func preview(
    data: Data, snapshot: GlassLayoutSnapshot
  ) throws -> GlassLayoutPreview {
    guard !data.isEmpty, data.count <= maximumBytes else {
      throw ImportedGlassLayoutError.invalidInput
    }
    let plan: OfflineGlassLayoutPlan
    do {
      plan = try JSONDecoder().decode(OfflineGlassLayoutPlan.self, from: data)
    } catch {
      throw ImportedGlassLayoutError.invalidInput
    }
    guard plan.schemaVersion == 1,
      plan.coordinateSpace == "display_visible_frame_top_left",
      plan.unit == "logical_point"
    else {
      throw ImportedGlassLayoutError.unsupportedPlan
    }
    guard plan.revision == String(snapshot.revision),
      plan.topologyRevision == String(snapshot.topologyRevision)
    else {
      throw ImportedGlassLayoutError.stalePlan
    }
    guard !plan.changes.isEmpty, plan.changes.count <= maximumChanges else {
      throw ImportedGlassLayoutError.invalidInput
    }

    let inspection = try InspectGlassLayoutUseCase.execute(
      snapshot: snapshot, grantedIDs: Set(snapshot.glasses.keys))
    let current = Dictionary(uniqueKeysWithValues: inspection.glasses.map { ($0.id, $0.frame) })
    let display = snapshot.display
    let placements = try plan.changes.map { change in
      guard current[change.id] == change.before else {
        throw ImportedGlassLayoutError.changedTarget
      }
      let rect = change.after
      let placement = try GlassPlacement(
        x: display.x + rect.x, y: display.y + display.height - rect.y - rect.height,
        width: rect.width, height: rect.height, displayHint: display.displayHint)
      return (GlassID(rawValue: change.id), placement)
    }
    return try GlassLayoutPreview.explicit(placements: placements, snapshot: snapshot)
  }
}
