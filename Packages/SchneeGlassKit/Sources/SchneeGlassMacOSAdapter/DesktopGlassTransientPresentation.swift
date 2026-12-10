import Foundation
import SchneeGlassDomain

/// Session-local presentation overlay. The coordinator retains ownership of base visibility,
/// configuration, file interactions and native panels. This value does not grant access.
public struct DesktopGlassTransientPresentation: Sendable {
  public enum Mode: Equatable, Sendable {
    case hidden
    case collapsed
    case expanded
  }

  public struct PeekToken: Equatable, Sendable {
    fileprivate let value: UUID
  }

  private struct Peek: Sendable {
    let token: PeekToken
    var ids: Set<GlassID>
  }

  private var collapsedIDs: Set<GlassID> = []
  private var peek: Peek?

  public init() {}

  /// Reconcile against authoritative current IDs before rendering. Removed IDs lose all
  /// transient state. Re-registering an ID does not restore an expired Peek.
  public mutating func retainGlasses(_ currentIDs: Set<GlassID>) {
    collapsedIDs.formIntersection(currentIDs)
    if var current = peek {
      current.ids.formIntersection(currentIDs)
      peek = current.ids.isEmpty ? nil : current
    }
  }

  /// Revoked eligibility closes the affected Peek targets, even if they later
  /// become eligible again. The coordinator must call this on each authority
  /// transition, before rendering, and cancel on global privacy/focus changes.
  public mutating func reconcileEligibility(
    _ eligibleIDs: Set<GlassID>, currentIDs: Set<GlassID>
  ) {
    retainGlasses(currentIDs)
    if var current = peek {
      current.ids.formIntersection(eligibleIDs)
      peek = current.ids.isEmpty ? nil : current
    }
  }

  @discardableResult
  public mutating func setCollapsed(
    _ collapsed: Bool, for id: GlassID, currentIDs: Set<GlassID>
  ) -> Bool {
    retainGlasses(currentIDs)
    guard currentIDs.contains(id) else {
      return false
    }
    if collapsed {
      collapsedIDs.insert(id)
    } else {
      collapsedIDs.remove(id)
    }
    return true
  }

  /// One explicit Peek at a time, with an opaque token for stale release callbacks.
  /// Eligibility is supplied by the coordinator; this model never discovers panels.
  public mutating func beginPeek(
    ids: Set<GlassID>, eligibleIDs: Set<GlassID>, currentIDs: Set<GlassID>
  ) -> PeekToken? {
    reconcileEligibility(eligibleIDs, currentIDs: currentIDs)
    guard peek == nil, !ids.isEmpty,
      ids.isSubset(of: currentIDs), ids.isSubset(of: eligibleIDs)
    else {
      return nil
    }
    let token = PeekToken(value: UUID())
    peek = Peek(token: token, ids: ids)
    return token
  }

  public mutating func endPeek(_ token: PeekToken) {
    guard peek?.token == token else {
      return
    }
    peek = nil
  }

  /// Explicit global visibility/profile commands, lost focus, and privacy transitions
  /// must cancel Peek in the coordinator before rendering the new state.
  public mutating func cancelPeek() {
    peek = nil
  }

  public func mode(
    for id: GlassID, baseVisible: Bool, eligible: Bool, currentIDs: Set<GlassID>
  ) -> Mode {
    guard eligible, currentIDs.contains(id) else {
      return .hidden
    }
    if peek?.ids.contains(id) == true {
      return .expanded
    }
    guard baseVisible else {
      return .hidden
    }
    return collapsedIDs.contains(id) ? .collapsed : .expanded
  }
}
