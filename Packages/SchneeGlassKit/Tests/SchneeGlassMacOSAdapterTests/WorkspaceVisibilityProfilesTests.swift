import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassMacOSAdapter

@Test
@MainActor
func visibilityProfileSlotsRestoreAndRejectMalformedValues() throws {
  let suite = "VisibilityProfiles-\(UUID().uuidString)"
  let defaults = try #require(UserDefaults(suiteName: suite))
  defer { defaults.removePersistentDomain(forName: suite) }
  let store = WorkspaceVisibilityProfiles(defaults: defaults)
  let a = GlassID()
  let b = GlassID()
  #expect(store.load(.first) == nil)
  #expect(!store.save([], to: .first))
  #expect(store.save([a], to: .first))
  #expect(store.save([b], to: .second))
  let restored = WorkspaceVisibilityProfiles(defaults: defaults)
  #expect(restored.load(.first) == [a])
  #expect(restored.load(.second) == [b])
  defaults.set(["not-a-uuid"], forKey: "desktopGlass.visibilityProfile.v1.3")
  #expect(restored.load(.third) == nil)
  #expect(restored.load(.first) == [a])
}

@Test
func visibilityProfileRejectsMissingMembersWithoutChangingState() {
  let a = GlassID()
  let b = GlassID()
  let removed = GlassID()
  var state = DesktopGlassVisibilityState()
  let applied = state.applyProfile(visibleIDs: [a, removed], currentIDs: [a, b])
  #expect(applied)
  #expect(state.presentsPanel(for: a))
  #expect(!state.presentsPanel(for: b))
  let rejected = state.applyProfile(visibleIDs: [removed], currentIDs: [a, b])
  #expect(!rejected)
  #expect(state.presentsPanel(for: a))
  #expect(!state.presentsPanel(for: b))
  state.showAll()
  #expect(state.presentsPanel(for: b))
}

@Test
@MainActor
func visibilityProfilesRejectDuplicateAndOversizedMembership() throws {
  let suite = "VisibilityProfileLimits-\(UUID().uuidString)"
  let defaults = try #require(UserDefaults(suiteName: suite))
  defer { defaults.removePersistentDomain(forName: suite) }
  let store = WorkspaceVisibilityProfiles(defaults: defaults)
  let a = GlassID()
  #expect(store.save([a], to: .first))
  let excessive = Set((0...WorkspaceVisibilityProfiles.maximumMembers).map { _ in GlassID() })
  #expect(!store.save(excessive, to: .first))
  #expect(store.load(.first) == [a])
  defaults.set(
    [a.rawValue.uuidString, a.rawValue.uuidString], forKey: "desktopGlass.visibilityProfile.v1.2")
  #expect(store.load(.second) == nil)
  defaults.set(
    excessive.map(\.rawValue.uuidString), forKey: "desktopGlass.visibilityProfile.v1.3")
  #expect(store.load(.third) == nil)
}
