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
  let mutationResult1 = overlay.setCollapsed(true, for: a, currentIDs: ids)
  #expect(mutationResult1)
  let tokenCandidate = overlay.beginPeek(ids: [a], eligibleIDs: ids, currentIDs: ids)
  let token = try #require(tokenCandidate)
  #expect(
    overlay.mode(
      for: a, baseVisible: base.presentsPanel(for: a), eligible: true, currentIDs: ids) == .expanded
  )
  #expect(
    overlay.mode(
      for: b, baseVisible: base.presentsPanel(for: b), eligible: true, currentIDs: ids) == .hidden
  )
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
  let mutationResult2 = overlay.beginPeek(ids: [], eligibleIDs: [a], currentIDs: [a])
  #expect(mutationResult2 == nil)
  let mutationResult3 = overlay.beginPeek(ids: [b], eligibleIDs: [a, b], currentIDs: [a])
  #expect(mutationResult3 == nil)
  let mutationResult4 = overlay.beginPeek(ids: [a], eligibleIDs: [], currentIDs: [a])
  #expect(mutationResult4 == nil)
  let mutationResult5 = overlay.setCollapsed(true, for: b, currentIDs: [a])
  #expect(!mutationResult5)
  let tokenCandidate = overlay.beginPeek(ids: [a], eligibleIDs: [a], currentIDs: [a])
  let token = try #require(tokenCandidate)
  #expect(overlay.mode(for: a, baseVisible: true, eligible: false, currentIDs: [a]) == .hidden)
  let mutationResult6 = overlay.beginPeek(ids: [a], eligibleIDs: [a], currentIDs: [a])
  #expect(mutationResult6 == nil)
  overlay.endPeek(token)
}

@Test
func removedGlassAndStalePeekReleaseCannotRestoreOldState() throws {
  let a = GlassID()
  let b = GlassID()
  var overlay = DesktopGlassTransientPresentation()
  let mutationResult7 = overlay.setCollapsed(true, for: a, currentIDs: [a])
  #expect(mutationResult7)
  let oldCandidate = overlay.beginPeek(ids: [a], eligibleIDs: [a], currentIDs: [a])
  let old = try #require(oldCandidate)
  overlay.retainGlasses([b])
  #expect(overlay.mode(for: a, baseVisible: true, eligible: true, currentIDs: [b]) == .hidden)
  let freshCandidate = overlay.beginPeek(ids: [b], eligibleIDs: [b], currentIDs: [a, b])
  let fresh = try #require(freshCandidate)
  overlay.endPeek(old)
  #expect(
    overlay.mode(for: b, baseVisible: false, eligible: true, currentIDs: [a, b]) == .expanded
  )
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
  let tokenCandidate = overlay.beginPeek(ids: [a, b], eligibleIDs: [a, b], currentIDs: [a, b])
  let token = try #require(tokenCandidate)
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
  let tokenCandidate = overlay.beginPeek(ids: ids, eligibleIDs: ids, currentIDs: ids)
  let token = try #require(tokenCandidate)
  overlay.reconcileEligibility([b], currentIDs: ids)
  #expect(overlay.mode(for: a, baseVisible: false, eligible: true, currentIDs: ids) == .hidden)
  #expect(overlay.mode(for: b, baseVisible: false, eligible: true, currentIDs: ids) == .expanded)
  overlay.reconcileEligibility([], currentIDs: ids)
  let freshCandidate = overlay.beginPeek(ids: [a], eligibleIDs: ids, currentIDs: ids)
  let fresh = try #require(freshCandidate)
  overlay.endPeek(token)
  #expect(overlay.mode(for: a, baseVisible: false, eligible: true, currentIDs: ids) == .expanded)
  overlay.endPeek(fresh)
}
