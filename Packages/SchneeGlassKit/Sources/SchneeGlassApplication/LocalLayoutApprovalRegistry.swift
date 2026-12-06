import Foundation
import SchneeGlassDomain

public enum LocalLayoutApprovalError: Error, Equatable, Sendable {
  case invalidScope
  case capacityReached
  case unknownOrExpired
  case wrongClient
  case changedPlan
}

/// Trusted metadata supplied by an already-authenticated transport adapter.
/// This value is not a credential, and must never be constructed directly from
/// a client-supplied session ID or requested scope.
public struct LocalLayoutClientContext: Sendable {
  public let sessionID: UUID
  public let permittedGlassIDs: Set<GlassID>

  public init(sessionID: UUID, permittedGlassIDs: Set<GlassID>) {
    self.sessionID = sessionID
    self.permittedGlassIDs = permittedGlassIDs
  }
}

/// In-memory, one-shot authorization binding. A grant ID is only a lookup
/// key, not a bearer secret. The caller must authenticate the connection and
/// collect explicit native user approval before issuing a grant.
public actor LocalLayoutApprovalRegistry {
  private struct Approval: Sendable {
    let sessionID: UUID
    let before: [GlassLayoutState]
    let after: [PlannedGlassLayout]
    let revision: UInt64
    let topologyRevision: UInt64
    let expiresAt: ContinuousClock.Instant
  }

  public static let maximumApprovals = 32
  public static let lifetime: Duration = .seconds(30)
  private var approvals: [UUID: Approval] = [:]
  private let now: @Sendable () -> ContinuousClock.Instant

  public init(now: @escaping @Sendable () -> ContinuousClock.Instant = { ContinuousClock().now }) {
    self.now = now
  }

  /// Only the trusted native approval owner may call this after user consent.
  public func issue(
    client: LocalLayoutClientContext, preview: GlassLayoutPreview
  ) throws -> UUID {
    let instant = now()
    prune(at: instant)
    let ids = Set(preview.before.map(\.id))
    guard !ids.isEmpty, ids == Set(preview.after.map(\.id)),
      ids.isSubset(of: client.permittedGlassIDs)
    else {
      throw LocalLayoutApprovalError.invalidScope
    }
    guard approvals.count < Self.maximumApprovals else {
      throw LocalLayoutApprovalError.capacityReached
    }
    let id = UUID()
    approvals[id] = Approval(
      sessionID: client.sessionID, before: preview.before, after: preview.after,
      revision: preview.revision, topologyRevision: preview.topologyRevision,
      expiresAt: instant.advanced(by: Self.lifetime))
    return id
  }

  /// Consume exactly once. A successful grant is not a persistence commit.
  /// Revalidate current authoritative state and run the existing mutation gate.
  public func consume(
    id: UUID, client: LocalLayoutClientContext, preview: GlassLayoutPreview
  ) throws {
    prune(at: now())
    guard let approval = approvals[id] else {
      throw LocalLayoutApprovalError.unknownOrExpired
    }
    guard approval.sessionID == client.sessionID else {
      throw LocalLayoutApprovalError.wrongClient
    }
    guard Set(preview.before.map(\.id)).isSubset(of: client.permittedGlassIDs) else {
      throw LocalLayoutApprovalError.invalidScope
    }
    guard approval.revision == preview.revision,
      approval.topologyRevision == preview.topologyRevision,
      approval.before == preview.before, approval.after == preview.after
    else {
      throw LocalLayoutApprovalError.changedPlan
    }
    approvals.removeValue(forKey: id)
  }

  public func revoke(sessionID: UUID) {
    approvals = approvals.filter { $0.value.sessionID != sessionID }
  }

  public func revokeAll() {
    approvals.removeAll()
  }

  private func prune(at instant: ContinuousClock.Instant) {
    approvals = approvals.filter { $0.value.expiresAt > instant }
  }
}
