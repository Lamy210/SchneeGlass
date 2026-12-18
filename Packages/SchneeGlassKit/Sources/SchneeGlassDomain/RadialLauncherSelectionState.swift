import Foundation

/// Session-local selection for the fixed eight-slot presentation. No action identity,
/// authorization, native panel, persistence, shortcut or dispatch is represented here.
/// The native coordinator owns a single instance and serializes input and invalidation.
public struct RadialLauncherSelectionState: Sendable {
  /// Identifies a presentation revision, not an access capability.
  public struct PresentationToken: Hashable, Sendable {
    fileprivate let session: UUID
    fileprivate let revision: UUID
  }

  public struct Presentation: Equatable, Sendable {
    public let token: PresentationToken
    public let enabledSlots: Set<Int>
    public let selectedSlot: Int?
  }

  public private(set) var presentation: Presentation?

  public init() {}

  /// Begin without selection. Repeated open events cannot replace an active session.
  public mutating func present(enabledSlots: Set<Int>) -> PresentationToken? {
    guard presentation == nil, Self.valid(enabledSlots) else {
      return nil
    }
    let token = PresentationToken(session: UUID(), revision: UUID())
    presentation = Presentation(
      token: token, enabledSlots: enabledSlots, selectedSlot: nil)
    return token
  }

  /// Replace the authorized projection and invalidate the old selection, even
  /// when the enabled slot set is identical. An invalid current replacement closes
  /// the presentation; a stale callback cannot modify or close a newer revision.
  public mutating func replaceProjection(
    for token: PresentationToken, enabledSlots: Set<Int>
  ) -> PresentationToken? {
    guard presentation?.token == token else {
      return nil
    }
    guard Self.valid(enabledSlots) else {
      presentation = nil
      return nil
    }
    let fresh = PresentationToken(session: token.session, revision: UUID())
    presentation = Presentation(
      token: fresh, enabledSlots: enabledSlots, selectedSlot: nil)
    return fresh
  }

  /// Record only a physical selection; nil represents the dead zone or no hit.
  /// An unavailable slot clears the previous selection instead of snapping.
  /// Returns true for a current enabled slot or nil. An unavailable current slot
  /// returns false and clears; a stale token returns false and preserves the state.
  /// Neither result authorizes dispatch. Delivery order belongs to the coordinator.
  @discardableResult
  public mutating func select(_ slot: Int?, in token: PresentationToken) -> Bool {
    guard let current = presentation, current.token == token else {
      return false
    }
    let selected: Int? = slot.flatMap { current.enabledSlots.contains($0) ? $0 : nil }
    presentation = Presentation(
      token: token, enabledSlots: current.enabledSlots, selectedSlot: selected)
    return slot == selected
  }

  /// Close from an input callback only if it still belongs to this revision.
  @discardableResult
  public mutating func cancel(_ token: PresentationToken) -> Bool {
    guard presentation?.token == token else {
      return false
    }
    presentation = nil
    return true
  }

  /// Authoritative focus, privacy, registration or topology invalidation.
  /// Must be invoked by the current owner, never by a delayed input callback.
  /// Native monitor teardown and clearance of other projections are caller duties.
  public mutating func invalidate() {
    presentation = nil
  }

  private static func valid(_ slots: Set<Int>) -> Bool {
    let count = RadialLauncherGeometryPlanner.slotCount
    return slots.count <= count && slots.allSatisfy { (0..<count).contains($0) }
  }
}
