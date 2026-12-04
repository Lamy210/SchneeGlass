@testable import SchneeGlassDomain
import Testing

@Test
func semanticGridPlacesTargetsInStableTopLeftOrder() throws {
    let targets = (0..<4).map { _ in GlassLayoutTarget(id: GlassID()) }
    let display = GlassLayoutDisplay(x: -1200, y: -80, width: 1200, height: 800, displayHint: "Fixture")
    let plan = try SemanticGlassLayoutPlanner.grid(
        targets: targets, display: display, columns: 2, margin: 20, gap: 10
    )
    #expect(plan.map(\.id) == targets.map(\.id))
    #expect(plan.map { $0.placement.x } == [-1180, -595, -1180, -595])
    #expect(plan.map { $0.placement.y } == [325, 325, -60, -60])
    #expect(plan.allSatisfy {
        $0.placement.width == 575 && $0.placement.height == 375 && $0.placement.displayHint == "Fixture"
    })
    #expect(plan == (try SemanticGlassLayoutPlanner.grid(
        targets: targets, display: display, columns: 2, margin: 20, gap: 10
    )))
}

@Test
func semanticGridSupportsSingleRowAndPortraitStack() throws {
    let targets = (0..<2).map { _ in GlassLayoutTarget(id: GlassID()) }
    let horizontal = try SemanticGlassLayoutPlanner.grid(
        targets: targets,
        display: GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 500),
        columns: 2,
        margin: 0,
        gap: 0
    )
    #expect(horizontal.map { $0.placement.x } == [0, 500])
    #expect(horizontal.map { $0.placement.width } == [500, 500])

    let vertical = try SemanticGlassLayoutPlanner.grid(
        targets: targets,
        display: GlassLayoutDisplay(x: 1000, y: 50, width: 500, height: 1000),
        columns: 1,
        margin: 0,
        gap: 0
    )
    #expect(vertical.map { $0.placement.y } == [550, 50])
    #expect(vertical.map { $0.placement.height } == [500, 500])
}

@Test
func semanticGridHandlesPartialLastRowAndFractionalDimensions() throws {
    let targets = (0..<5).map { _ in GlassLayoutTarget(id: GlassID()) }
    let display = GlassLayoutDisplay(x: -1500.5, y: 30.25, width: 1500.75, height: 800.5)
    let plan = try SemanticGlassLayoutPlanner.grid(
        targets: targets, display: display, columns: 3, margin: 12, gap: 8
    )
    #expect(plan.count == 5)
    for item in plan {
        let p = item.placement
        #expect(p.x >= display.x)
        #expect(p.y >= display.y)
        #expect(p.x + p.width <= display.x + display.width)
        #expect(p.y + p.height <= display.y + display.height)
    }
    for i in plan.indices {
        for j in plan.indices where j > i {
            let a = plan[i].placement
            let b = plan[j].placement
            #expect(a.x + a.width <= b.x || b.x + b.width <= a.x ||
                a.y + a.height <= b.y || b.y + b.height <= a.y)
        }
    }
}

@Test
func semanticGridRejectsLockedAndDuplicateTargets() {
    let id = GlassID()
    let display = GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 800)
    #expect(throws: GlassLayoutPlanningError.lockedTarget(id)) {
        try SemanticGlassLayoutPlanner.grid(
            targets: [GlassLayoutTarget(id: id, isPositionLocked: true)],
            display: display,
            columns: 1
        )
    }
    #expect(throws: GlassLayoutPlanningError.duplicateTarget(id)) {
        try SemanticGlassLayoutPlanner.grid(
            targets: [GlassLayoutTarget(id: id), GlassLayoutTarget(id: id)],
            display: display,
            columns: 2
        )
    }
}

@Test
func semanticGridRejectsInvalidNumbersAndImpossibleLayouts() {
    let targets = [GlassLayoutTarget(id: GlassID())]
    let display = GlassLayoutDisplay(x: 0, y: 0, width: 1000, height: 800)
    #expect(throws: GlassLayoutPlanningError.invalidDisplay) {
        try SemanticGlassLayoutPlanner.grid(
            targets: targets,
            display: GlassLayoutDisplay(x: .infinity, y: 0, width: 1000, height: 800),
            columns: 1
        )
    }
    #expect(throws: GlassLayoutPlanningError.invalidSpacing) {
        try SemanticGlassLayoutPlanner.grid(targets: targets, display: display, columns: 1, gap: .nan)
    }
    #expect(throws: GlassLayoutPlanningError.invalidSpacing) {
        try SemanticGlassLayoutPlanner.grid(targets: targets, display: display, columns: 1, margin: -1)
    }
    #expect(throws: GlassLayoutPlanningError.invalidColumnCount) {
        try SemanticGlassLayoutPlanner.grid(targets: targets, display: display, columns: Int.max)
    }
    #expect(throws: GlassLayoutPlanningError.invalidTargetCount) {
        try SemanticGlassLayoutPlanner.grid(targets: [], display: display, columns: 1)
    }
    #expect(throws: GlassLayoutPlanningError.invalidTargetCount) {
        try SemanticGlassLayoutPlanner.grid(
            targets: (0..<65).map { _ in GlassLayoutTarget(id: GlassID()) },
            display: display,
            columns: 1
        )
    }
    #expect(throws: GlassLayoutPlanningError.insufficientSpace) {
        try SemanticGlassLayoutPlanner.grid(
            targets: targets,
            display: GlassLayoutDisplay(x: 0, y: 0, width: 239, height: 159),
            columns: 1,
            margin: 0,
            gap: 0
        )
    }
}
