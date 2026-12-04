import Foundation

/// A display's usable rectangle in AppKit global logical points (bottom-left origin).
/// Display identity is supplied by the caller; this value never discovers a screen.
public struct GlassLayoutDisplay: Hashable, Sendable {
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double
    public let displayHint: String?

    public init(x: Double, y: Double, width: Double, height: Double, displayHint: String? = nil) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.displayHint = displayHint
    }
}

public struct GlassLayoutTarget: Hashable, Sendable {
    public let id: GlassID
    public let isPositionLocked: Bool

    public init(id: GlassID, isPositionLocked: Bool = false) {
        self.id = id
        self.isPositionLocked = isPositionLocked
    }
}

public struct PlannedGlassLayout: Hashable, Sendable {
    public let id: GlassID
    public let placement: GlassPlacement
}

public enum GlassLayoutPlanningError: Error, Equatable, Sendable {
    case invalidDisplay
    case invalidSpacing
    case invalidTargetCount
    case invalidColumnCount
    case duplicateTarget(GlassID)
    case lockedTarget(GlassID)
    case insufficientSpace
}

/// Pure, deterministic planner. The caller owns screen discovery, authorization,
/// revision checking, persistence and actual window updates. A plan is not authorization.
public enum SemanticGlassLayoutPlanner {
    public static let maximumTargets = 64

    /// Fill equally sized cells in caller-supplied order, left to right, then top to bottom.
    /// One column is a vertical stack; one column per target is a horizontal row.
    /// Spacing and dimensions are logical points. Cell sizes are rounded down to whole
    /// points so rounding cannot expand the requested grid beyond the usable display.
    /// Non-target windows are not considered; no global non-overlap guarantee is implied.
    public static func grid(
        targets: [GlassLayoutTarget],
        display: GlassLayoutDisplay,
        columns: Int,
        margin: Double = 12,
        gap: Double = 8
    ) throws -> [PlannedGlassLayout] {
        // A conservative numeric bound keeps coordinate arithmetic well-conditioned
        // even for untrusted inputs. This is not a physical display resolution limit.
        let coordinateLimit = 1_000_000.0
        let values = [display.x, display.y, display.width, display.height]
        guard values.allSatisfy({ $0.isFinite && abs($0) <= coordinateLimit }),
              display.width > 0,
              display.height > 0
        else {
            throw GlassLayoutPlanningError.invalidDisplay
        }
        guard margin.isFinite, gap.isFinite,
              margin >= 0, gap >= 0,
              margin <= coordinateLimit, gap <= coordinateLimit
        else {
            throw GlassLayoutPlanningError.invalidSpacing
        }
        guard !targets.isEmpty, targets.count <= maximumTargets else {
            throw GlassLayoutPlanningError.invalidTargetCount
        }
        guard columns >= 1, columns <= targets.count else {
            throw GlassLayoutPlanningError.invalidColumnCount
        }

        var seen: Set<GlassID> = []
        for target in targets {
            guard seen.insert(target.id).inserted else {
                throw GlassLayoutPlanningError.duplicateTarget(target.id)
            }
            guard !target.isPositionLocked else {
                throw GlassLayoutPlanningError.lockedTarget(target.id)
            }
        }

        let rows = (targets.count + columns - 1) / columns
        let availableWidth = display.width - 2 * margin - Double(columns - 1) * gap
        let availableHeight = display.height - 2 * margin - Double(rows - 1) * gap
        let width = floor(availableWidth / Double(columns))
        let height = floor(availableHeight / Double(rows))
        guard width >= GlassPlacement.minimumWidth, height >= GlassPlacement.minimumHeight else {
            throw GlassLayoutPlanningError.insufficientSpace
        }

        return try targets.enumerated().map { index, target in
            let column = index % columns
            let row = index / columns
            let x = display.x + margin + Double(column) * (width + gap)
            let y = display.y + display.height - margin - height - Double(row) * (height + gap)
            // Explicit containment check also protects against floating-point roundoff.
            guard x >= display.x, y >= display.y,
                  x + width <= display.x + display.width,
                  y + height <= display.y + display.height
            else {
                throw GlassLayoutPlanningError.insufficientSpace
            }
            return PlannedGlassLayout(
                id: target.id,
                placement: try GlassPlacement(
                    x: x,
                    y: y,
                    width: width,
                    height: height,
                    displayHint: display.displayHint
                )
            )
        }
    }
}
