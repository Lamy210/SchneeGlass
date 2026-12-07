import Foundation
import SchneeGlassDomain
import Synchronization
import Testing

@testable import SchneeGlassApplication

private func approvalFixture() throws -> (LocalLayoutClientContext, GlassLayoutPreview) {
  let id = GlassID()
  let placement = try GlassPlacement(x: 20, y: 20)
  let snapshot = GlassLayoutSnapshot(
    revision: 1, topologyRevision: 2,
    display: GlassLayoutDisplay(x: 0, y: 0, width: 1200, height: 800),
    glasses: [id: GlassLayoutState(id: id, placement: placement, isPositionLocked: false)])
  let preview = try GlassLayoutPreview.grid(targetIDs: [id], snapshot: snapshot, columns: 1)
  return (LocalLayoutClientContext(sessionID: UUID(), permittedGlassIDs: [id]), preview)
}

@Test
func localLayoutGrantIsScopedAndSingleUse() async throws {
  let (client, preview) = try approvalFixture()
  let registry = LocalLayoutApprovalRegistry()
  let id = try await registry.issue(client: client, preview: preview)
  let foreign = LocalLayoutClientContext(
    sessionID: UUID(), permittedGlassIDs: client.permittedGlassIDs)
  await #expect(throws: LocalLayoutApprovalError.wrongClient) {
    try await registry.consume(id: id, client: foreign, preview: preview)
  }
  let revokedScope = LocalLayoutClientContext(
    sessionID: client.sessionID, permittedGlassIDs: [])
  await #expect(throws: LocalLayoutApprovalError.invalidScope) {
    try await registry.consume(id: id, client: revokedScope, preview: preview)
  }
  try await registry.consume(id: id, client: client, preview: preview)
  await #expect(throws: LocalLayoutApprovalError.unknownOrExpired) {
    try await registry.consume(id: id, client: client, preview: preview)
  }
}

@Test
func localLayoutGrantRejectsChangedPlanAndRevokedSession() async throws {
  let (client, preview) = try approvalFixture()
  let registry = LocalLayoutApprovalRegistry()
  let id = try await registry.issue(client: client, preview: preview)
  let state = try #require(preview.before.first)
  let snapshot = GlassLayoutSnapshot(
    revision: preview.revision, topologyRevision: preview.topologyRevision,
    display: GlassLayoutDisplay(x: 0, y: 0, width: 1200, height: 800),
    glasses: [state.id: state])
  let changed = try GlassLayoutPreview.grid(
    targetIDs: [state.id], snapshot: snapshot, columns: 1, margin: 20)
  await #expect(throws: LocalLayoutApprovalError.changedPlan) {
    try await registry.consume(id: id, client: client, preview: changed)
  }
  await registry.revoke(sessionID: client.sessionID)
  await #expect(throws: LocalLayoutApprovalError.unknownOrExpired) {
    try await registry.consume(id: id, client: client, preview: preview)
  }
}

@Test
func localLayoutGrantBoundsOutstandingApprovals() async throws {
  let (client, preview) = try approvalFixture()
  let instant = ContinuousClock().now
  let registry = LocalLayoutApprovalRegistry(now: { instant })
  for _ in 0..<LocalLayoutApprovalRegistry.maximumApprovals {
    _ = try await registry.issue(client: client, preview: preview)
  }
  await #expect(throws: LocalLayoutApprovalError.capacityReached) {
    try await registry.issue(client: client, preview: preview)
  }
  await registry.revokeAll()
  _ = try await registry.issue(client: client, preview: preview)
}

private final class ApprovalTestClock: Sendable {
  private let instant: Mutex<ContinuousClock.Instant>

  init(_ start: ContinuousClock.Instant) {
    instant = Mutex(start)
  }

  func now() -> ContinuousClock.Instant {
    instant.withLock { $0 }
  }

  func set(_ value: ContinuousClock.Instant) {
    instant.withLock { $0 = value }
  }
}

@Test
func localLayoutGrantExpiresAtExactDeadlineAndReleasesCapacity() async throws {
  let (client, preview) = try approvalFixture()
  let start = ContinuousClock().now
  let clock = ApprovalTestClock(start)
  let registry = LocalLayoutApprovalRegistry(now: { clock.now() })
  let first = try await registry.issue(client: client, preview: preview)
  let second = try await registry.issue(client: client, preview: preview)
  clock.set(start.advanced(by: .seconds(29)))
  try await registry.consume(id: first, client: client, preview: preview)
  clock.set(start.advanced(by: LocalLayoutApprovalRegistry.lifetime))
  await #expect(throws: LocalLayoutApprovalError.unknownOrExpired) {
    try await registry.consume(id: second, client: client, preview: preview)
  }
  for _ in 0..<LocalLayoutApprovalRegistry.maximumApprovals {
    _ = try await registry.issue(client: client, preview: preview)
  }
}

@Test
func localLayoutGrantAllowsExactlyOneConcurrentConsumer() async throws {
  let (client, preview) = try approvalFixture()
  let registry = LocalLayoutApprovalRegistry()
  let id = try await registry.issue(client: client, preview: preview)
  let successes = await withTaskGroup(of: Bool.self, returning: Int.self) { group in
    for _ in 0..<8 {
      group.addTask {
        do {
          try await registry.consume(id: id, client: client, preview: preview)
          return true
        } catch {
          #expect(error as? LocalLayoutApprovalError == .unknownOrExpired)
          return false
        }
      }
    }
    var count = 0
    for await success in group where success {
      count += 1
    }
    return count
  }
  #expect(successes == 1)
}
