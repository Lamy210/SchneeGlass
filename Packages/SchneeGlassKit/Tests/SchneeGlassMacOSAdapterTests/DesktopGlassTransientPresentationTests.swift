import SchneeGlassDomain
import Testing

@testable import SchneeGlassMacOSAdapter

@Test
func peekDoesNotReplaceBaseVisibilityOrCollapse() throws {
  let a = GlassID()
  let b = GlassID()
  let ids: Set<GlassID> = [a, b]
  var overlay = DesktopGlassTransientPresentation()
  var base = DesktopGlassVisibilityState()
  base.hideAll()
  #expect(overlay.setCollapsed(true, for: a, currentIDs: ids))
  let token = try #require(overlay.beginPeek(ids: [a], eligibleIDs: ids, currentIDs: ids))
  #expect(
    overlay.mode(
      for: a, baseVisible: base.presentsPanel(for: a), eligible: true, currentIDs: ids) == .expanded)
  #expect(
    overlay.mode(
      for: b, baseVisible: base.presentsPanel(for: b), eligible: true, currentIDs: ids) == .hidden)
  #expect(!base.presentsPanel(for: a))
  overlay.endPeek(token)
  #expect(overlay.mode(for: a, baseVisible: false, eligible: true, currentIDs: ids) == .hidden)
  base.showAll()
  #expect(overlay.mode(for: a, baseVisible: true, eligible: true, currentIDs: ids) == .collapsed)
}

@Test
func peekRejectsUnknownTargetsAndIneligiblePanels() throws {
  let a = GlassID()
  let b = GlassID()
  var overlay = DesktopGlassTransientPresentation()
  #expect(overlay.beginPeek(ids: [], eligibleIDs: [a], currentIDs: [a]) == nil)
  #expect(overlay.beginPeek(ids: [b], eligibleIDs: [a, b], currentIDs: [a]) == nil)
  #expect(overlay.beginPeek(ids: [a], eligibleIDs: [], currentIDs: [a]) == nil)
  #expect(!overlay.setCollapsed(true, for: b, currentIDs: [a]))
  let token = try #require(overlay.beginPeek(ids: [a], eligibleIDs: [a], currentIDs: [a]))
  #expect(overlay.mode(for: a, baseVisible: true, eligible: false, currentIDs: [a]) == .hidden)
  #expect(overlay.beginPeek(ids: [a], eligibleIDs: [a], currentIDs: [a]) == nil)
  overlay.endPeek(token)
}

@Test
func removedGlassAndStalePeekReleaseCannotRestoreOldState() throws {
  let a = GlassID()
  let b = GlassID()
  var overlay = DesktopGlassTransientPresentation()
  #expect(overlay.setCollapsed(true, for: a, currentIDs: [a]))
  let old = try #require(overlay.beginPeek(ids: [a], eligibleIDs: [a], currentIDs: [a]))
  overlay.retainGlasses([b])
  #expect(overlay.mode(for: a, baseVisible: true, eligible: true, currentIDs: [b]) == .hidden)
  let fresh = try #require(overlay.beginPeek(ids: [b], eligibleIDs: [b], currentIDs: [a, b]))
  overlay.endPeek(old)
  #expect(overlay.mode(for: b, baseVisible: false, eligible: true, currentIDs: [a, b]) == .expanded)
  #expect(overlay.mode(for: a, baseVisible: true, eligible: true, currentIDs: [a, b]) == .expanded)
  overlay.cancelPeek()
  #expect(overlay.mode(for: b, baseVisible: false, eligible: true, currentIDs: [a, b]) == .hidden)
  overlay.endPeek(fresh)
}

@Test
func partialRemovalDuringPeekRetainsOnlyCurrentTargets() throws {
  let a = GlassID()
  let b = GlassID()
  var overlay = DesktopGlassTransientPresentation()
  let token = try #require(overlay.beginPeek(ids: [a, b], eligibleIDs: [a, b], currentIDs: [a, b]))
  overlay.retainGlasses([b])
  #expect(overlay.mode(for: a, baseVisible: false, eligible: true, currentIDs: [a, b]) == .hidden)
  #expect(overlay.mode(for: b, baseVisible: false, eligible: true, currentIDs: [b]) == .expanded)
  overlay.endPeek(token)
  #expect(overlay.mode(for: b, baseVisible: false, eligible: true, currentIDs: [b]) == .hidden)
}

@Test
func lostEligibilityDoesNotReopenPeekWhenAccessReturns() throws {
  let a = GlassID()
  let b = GlassID()
  let ids: Set<GlassID> = [a, b]
  var overlay = DesktopGlassTransientPresentation()
  let token = try #require(overlay.beginPeek(ids: ids, eligibleIDs: ids, currentIDs: ids))
  overlay.reconcileEligibility([b], currentIDs: ids)
  #expect(overlay.mode(for: a, baseVisible: false, eligible: true, currentIDs: ids) == .hidden)
  #expect(overlay.mode(for: b, baseVisible: false, eligible: true, currentIDs: ids) == .expanded)
  overlay.reconcileEligibility([], currentIDs: ids)
  let fresh = try #require(overlay.beginPeek(ids: [a], eligibleIDs: ids, currentIDs: ids))
  overlay.endPeek(token)
  #expect(overlay.mode(for: a, baseVisible: false, eligible: true, currentIDs: ids) == .expanded)
  overlay.endPeek(fresh)
}
