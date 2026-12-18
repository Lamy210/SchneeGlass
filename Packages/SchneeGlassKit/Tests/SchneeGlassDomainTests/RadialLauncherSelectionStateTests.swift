import SchneeGlassDomain
import Testing

@Test
func radialSelectionStartsWithoutSelectionAndRejectsRepeatedOpen() throws {
  var state = RadialLauncherSelectionState()
  #expect(state.presentation == nil)
  let candidate = state.present(enabledSlots: [0, 7])
  let token = try #require(candidate)
  #expect(state.presentation?.selectedSlot == nil)
  let selected = state.select(7, in: token)
  #expect(selected)
  let repeated = state.present(enabledSlots: [1])
  #expect(repeated == nil)
  #expect(state.presentation?.token == token)
  #expect(state.presentation?.enabledSlots == [0, 7])
  #expect(state.presentation?.selectedSlot == 7)
}

@Test
func radialSelectionClearsOnDeadZoneAndUnavailableSlots() throws {
  var state = RadialLauncherSelectionState()
  let candidate = state.present(enabledSlots: [0, 7])
  let token = try #require(candidate)
  for unavailable in [1, -1, 8] {
    let selected = state.select(0, in: token)
    #expect(selected)
    let rejected = state.select(unavailable, in: token)
    #expect(!rejected)
    #expect(state.presentation?.selectedSlot == nil)
  }
  let selected = state.select(7, in: token)
  #expect(selected)
  let cleared = state.select(nil, in: token)
  #expect(cleared)
  #expect(state.presentation?.selectedSlot == nil)
}

@Test
func radialSelectionRevisionInvalidatesEvenWhenSlotSetIsUnchanged() throws {
  var state = RadialLauncherSelectionState()
  let candidate = state.present(enabledSlots: [0, 7])
  let old = try #require(candidate)
  let selected = state.select(0, in: old)
  #expect(selected)
  let replacement = state.replaceProjection(for: old, enabledSlots: [0, 7])
  let fresh = try #require(replacement)
  #expect(fresh != old)
  #expect(state.presentation?.selectedSlot == nil)
  let freshSelection = state.select(7, in: fresh)
  #expect(freshSelection)
  let before = try #require(state.presentation)
  let staleSlots: [Int?] = [0, 8, nil]
  for slot in staleSlots {
    let staleSelection = state.select(slot, in: old)
    #expect(!staleSelection)
    #expect(state.presentation == before)
  }
  let staleProjections: [Set<Int>] = [[0], [8]]
  for slots in staleProjections {
    let staleReplacement = state.replaceProjection(for: old, enabledSlots: slots)
    #expect(staleReplacement == nil)
    #expect(state.presentation == before)
  }
  let staleCancel = state.cancel(old)
  #expect(!staleCancel)
  #expect(state.presentation == before)
}

@Test
func radialSelectionClosedSessionCannotAffectReopenedSession() throws {
  var state = RadialLauncherSelectionState()
  let candidate = state.present(enabledSlots: [0])
  let old = try #require(candidate)
  let cancelled = state.cancel(old)
  #expect(cancelled)
  #expect(state.presentation == nil)
  let staleSelect = state.select(0, in: old)
  #expect(!staleSelect)
  let replacement = state.present(enabledSlots: [0])
  let fresh = try #require(replacement)
  #expect(fresh != old)
  let selected = state.select(0, in: fresh)
  #expect(selected)
  let before = try #require(state.presentation)
  let staleSlots: [Int?] = [0, 8, nil]
  for slot in staleSlots {
    let staleSelection = state.select(slot, in: old)
    #expect(!staleSelection)
    #expect(state.presentation == before)
  }
  let staleProjections: [Set<Int>] = [[7], [8]]
  for slots in staleProjections {
    let staleProjection = state.replaceProjection(for: old, enabledSlots: slots)
    #expect(staleProjection == nil)
    #expect(state.presentation == before)
  }
  let staleCancel = state.cancel(old)
  #expect(!staleCancel)
  #expect(state.presentation == before)
}

@Test
func radialSelectionInvalidProjectionClosesCurrentRevision() throws {
  var state = RadialLauncherSelectionState()
  let invalid = state.present(enabledSlots: [-1, 8])
  #expect(invalid == nil)
  #expect(state.presentation == nil)
  let candidate = state.present(enabledSlots: [0])
  let token = try #require(candidate)
  let selected = state.select(0, in: token)
  #expect(selected)
  let invalidReplacement = state.replaceProjection(for: token, enabledSlots: [8])
  #expect(invalidReplacement == nil)
  #expect(state.presentation == nil)
  let delayed = state.replaceProjection(for: token, enabledSlots: [0])
  #expect(delayed == nil)
  #expect(state.presentation == nil)
}

@Test
func radialSelectionAuthoritativeInvalidationDropsProjectionAndSelection() throws {
  var state = RadialLauncherSelectionState()
  let candidate = state.present(enabledSlots: [0])
  let old = try #require(candidate)
  let selected = state.select(0, in: old)
  #expect(selected)
  state.invalidate()
  #expect(state.presentation == nil)
  state.invalidate()
  let delayed = state.select(0, in: old)
  #expect(!delayed)
  let empty = state.present(enabledSlots: [])
  let fresh = try #require(empty)
  #expect(fresh != old)
  let unavailable = state.select(0, in: fresh)
  #expect(!unavailable)
  #expect(state.presentation?.enabledSlots.isEmpty == true)
  #expect(state.presentation?.selectedSlot == nil)
}

@Test
func radialSelectionAndGeometryUseSamePhysicalSlots() throws {
  let display = GlassLayoutDisplay(x: 0, y: 0, width: 400, height: 400)
  let center = RadialLauncherPoint(x: 200, y: 200)
  let layout = try RadialLauncherGeometryPlanner.plan(anchor: center, display: display)
  guard case .ring(let geometry) = layout else {
    Issue.record("Expected ring geometry")
    return
  }
  var state = RadialLauncherSelectionState()
  let candidate = state.present(enabledSlots: [0])
  let old = try #require(candidate)
  let first = try #require(state.presentation)
  let point = RadialLauncherPoint(x: 200, y: 260)
  let hit = try RadialLauncherGeometryPlanner.selectedSlot(
    at: point, geometry: geometry, enabledSlots: first.enabledSlots)
  #expect(hit == 0)
  let selected = state.select(hit, in: old)
  #expect(selected)
  let replacement = state.replaceProjection(for: old, enabledSlots: [1])
  let fresh = try #require(replacement)
  let stale = state.select(hit, in: old)
  #expect(!stale)
  let current = try #require(state.presentation)
  let unavailable = try RadialLauncherGeometryPlanner.selectedSlot(
    at: point, geometry: geometry, enabledSlots: current.enabledSlots)
  #expect(unavailable == nil)
  let cleared = state.select(unavailable, in: fresh)
  #expect(cleared)
  #expect(state.presentation?.selectedSlot == nil)
}
