import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassApplication

private enum LayoutCommitFixtureError: Error {
  case injected
}

private actor LayoutCommitFixtureStore: ConditionalConfigurationPersisting {
  private var configurations: [GlassConfiguration]
  private var writes = 0
  private let reject: Bool
  private let fail: Bool

  init(_ configurations: [GlassConfiguration], reject: Bool = false, fail: Bool = false) {
    self.configurations = configurations
    self.reject = reject
    self.fail = fail
  }

  func load() async throws -> [GlassConfiguration] {
    configurations
  }

  func save(_ configurations: [GlassConfiguration]) async throws {
    throw LayoutCommitFixtureError.injected
  }

  func save(
    _ configurations: [GlassConfiguration],
    ifCurrentMatches expected: [GlassConfiguration]
  ) async throws -> Bool {
    if fail {
      throw LayoutCommitFixtureError.injected
    }
    guard !reject, expected == self.configurations else {
      return false
    }
    self.configurations = configurations
    writes += 1
    return true
  }

  func writeCount() -> Int {
    writes
  }
}

private func layoutCommitConfiguration(x: Double) throws -> GlassConfiguration {
  try GlassConfiguration(
    title: "Fixture",
    source: FolderSource(bookmarkData: Data([1]), lastKnownPath: "/tmp/fixture"),
    placement: GlassPlacement(x: x, y: 20),
    showOnAllSpaces: true,
    createdAt: Date(timeIntervalSince1970: 0)
  )
}

private func layoutCommitSnapshot(
  _ configurations: [GlassConfiguration],
  revision: UInt64 = 1
) -> GlassLayoutSnapshot {
  let states = configurations.map {
    ($0.id, GlassLayoutState(id: $0.id, placement: $0.placement, isPositionLocked: false))
  }
  return GlassLayoutSnapshot(
    revision: revision,
    topologyRevision: 1,
    display: GlassLayoutDisplay(x: 0, y: 0, width: 1200, height: 800),
    glasses: Dictionary(uniqueKeysWithValues: states)
  )
}

@Test
func layoutCommitChangesOnlySelectedPlacements() async throws {
  let first = try layoutCommitConfiguration(x: 20)
  let second = try layoutCommitConfiguration(x: 500)
  let initial = [first, second]
  let store = LayoutCommitFixtureStore(initial)
  let snapshot = layoutCommitSnapshot(initial)
  let preview = try GlassLayoutPreview.grid(
    targetIDs: [first.id], snapshot: snapshot, columns: 1)
  let useCase = CommitGlassLayoutUseCase(configurationStore: store)
  let result = try await useCase.execute(preview: preview, currentSnapshot: snapshot)
  let saved = try await store.load()

  #expect(result == preview.after)
  #expect(saved.first?.placement == preview.after.first?.placement)
  #expect(saved.first?.source == first.source)
  #expect(saved.first?.title == first.title)
  #expect(saved.first?.showOnAllSpaces == first.showOnAllSpaces)
  #expect(saved.first?.createdAt == first.createdAt)
  #expect(saved.last == second)
  #expect(await store.writeCount() == 1)
}

@Test
func layoutCommitRejectsStaleSnapshotAndPersistedTarget() async throws {
  let first = try layoutCommitConfiguration(x: 20)
  let snapshot = layoutCommitSnapshot([first])
  let preview = try GlassLayoutPreview.grid(
    targetIDs: [first.id], snapshot: snapshot, columns: 1)
  let store = LayoutCommitFixtureStore([first])
  let useCase = CommitGlassLayoutUseCase(configurationStore: store)
  let stale = layoutCommitSnapshot([first], revision: 2)
  await #expect(throws: GlassLayoutPreviewError.staleRevision) {
    try await useCase.execute(preview: preview, currentSnapshot: stale)
  }
  #expect(await store.writeCount() == 0)

  let moved = try GlassConfiguration(
    id: first.id,
    title: first.title,
    source: first.source,
    placement: GlassPlacement(x: 80, y: 20),
    showOnAllSpaces: first.showOnAllSpaces,
    createdAt: first.createdAt
  )
  let changedStore = LayoutCommitFixtureStore([moved])
  let changedUseCase = CommitGlassLayoutUseCase(configurationStore: changedStore)
  await #expect(throws: CommitGlassLayoutError.configurationChanged) {
    try await changedUseCase.execute(preview: preview, currentSnapshot: snapshot)
  }
  #expect(await changedStore.writeCount() == 0)
}

@Test
func layoutCommitRejectsCASConflictAndSaveFailure() async throws {
  let first = try layoutCommitConfiguration(x: 20)
  let snapshot = layoutCommitSnapshot([first])
  let preview = try GlassLayoutPreview.grid(
    targetIDs: [first.id], snapshot: snapshot, columns: 1)
  let conflicted = LayoutCommitFixtureStore([first], reject: true)
  let failed = LayoutCommitFixtureStore([first], fail: true)
  let conflictCase = CommitGlassLayoutUseCase(configurationStore: conflicted)
  let failureCase = CommitGlassLayoutUseCase(configurationStore: failed)
  await #expect(throws: CommitGlassLayoutError.configurationChanged) {
    try await conflictCase.execute(preview: preview, currentSnapshot: snapshot)
  }
  await #expect(throws: CommitGlassLayoutError.saveFailed) {
    try await failureCase.execute(preview: preview, currentSnapshot: snapshot)
  }
  #expect(await conflicted.writeCount() == 0)
  #expect(await failed.writeCount() == 0)
}

@Test
func layoutCommitDoesNotWriteUnchangedPlacement() async throws {
  let initial = try layoutCommitConfiguration(x: 20)
  let initialSnapshot = layoutCommitSnapshot([initial])
  let firstPreview = try GlassLayoutPreview.grid(
    targetIDs: [initial.id], snapshot: initialSnapshot, columns: 1)
  let target = try #require(firstPreview.after.first)
  let aligned = try GlassConfiguration(
    id: initial.id,
    title: initial.title,
    source: initial.source,
    placement: target.placement,
    showOnAllSpaces: initial.showOnAllSpaces,
    createdAt: initial.createdAt
  )
  let store = LayoutCommitFixtureStore([aligned])
  let snapshot = layoutCommitSnapshot([aligned])
  let preview = try GlassLayoutPreview.grid(
    targetIDs: [aligned.id], snapshot: snapshot, columns: 1)
  let useCase = CommitGlassLayoutUseCase(configurationStore: store)
  _ = try await useCase.execute(preview: preview, currentSnapshot: snapshot)
  #expect(await store.writeCount() == 0)
}
