import SchneeGlassDomain
import Testing

@testable import SchneeGlassPresentation

@Test
func workspaceSplitUsesDistinctCurrentIdentities() {
  let a = GlassID()
  let b = GlassID()
  let c = GlassID()
  let resolved = WorkspaceViewLayout.resolve(
    mode: .split, ids: [a, b, c], primary: b, secondary: b, requiresList: false)
  #expect(resolved.mode == .split)
  #expect(resolved.primary == b)
  #expect(resolved.secondary == a)
  let filtered = WorkspaceViewLayout.resolve(
    mode: .split, ids: [a, c], primary: b, secondary: c, requiresList: false)
  #expect(filtered.primary == a)
  #expect(filtered.secondary == c)
}

@Test
func workspaceLayoutFallsBackToListWhenBusyOrInsufficientMembers() {
  let a = GlassID()
  let b = GlassID()
  let busy = WorkspaceViewLayout.resolve(
    mode: .split, ids: [a, b], primary: a, secondary: b, requiresList: true)
  #expect(busy.mode == .list)
  let single = WorkspaceViewLayout.resolve(
    mode: .tabs, ids: [a], primary: b, secondary: nil, requiresList: false)
  #expect(single.mode == .list)
  let tabs = WorkspaceViewLayout.resolve(
    mode: .tabs, ids: [a, b], primary: b, secondary: a, requiresList: false)
  #expect(tabs.primary == b)
  #expect(tabs.secondary == nil)
}

@Test
func workspaceLayoutDeduplicatesInputBeforeResolvingSelection() {
  let a = GlassID()
  let b = GlassID()
  let duplicateOnly = WorkspaceViewLayout.resolve(
    mode: .split, ids: [a, a], primary: a, secondary: a, requiresList: false)
  #expect(duplicateOnly.mode == .list)
  let mixed = WorkspaceViewLayout.resolve(
    mode: .split, ids: [a, a, b, b], primary: nil, secondary: a, requiresList: false)
  #expect(mixed.mode == .split)
  #expect(mixed.primary == a)
  #expect(mixed.secondary == b)
}
