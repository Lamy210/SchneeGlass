import Foundation
import SchneeGlassDomain

/// Fixed slots avoid storing folder names, paths or bookmark data.
public enum WorkspaceVisibilityProfileSlot: Int, CaseIterable, Sendable {
  case first = 1
  case second = 2
  case third = 3
}

/// A bounded preference-only store. Each slot is a single UserDefaults value.
/// Missing and malformed values are unavailable, not an empty profile.
@MainActor
public final class WorkspaceVisibilityProfiles {
  public static let maximumMembers = 256
  public static let maximumNameBytes = 192
  public static let maximumNameCharacters = 48
  private let defaults: UserDefaults
  private let keyPrefix: String

  public init(
    defaults: UserDefaults = .standard,
    keyPrefix: String = "desktopGlass.visibilityProfile.v1."
  ) {
    self.defaults = defaults
    self.keyPrefix = keyPrefix
  }

  public func save(_ ids: Set<GlassID>, to slot: WorkspaceVisibilityProfileSlot) -> Bool {
    guard !ids.isEmpty, ids.count <= Self.maximumMembers else {
      return false
    }
    defaults.set(ids.map(\.rawValue.uuidString).sorted(), forKey: key(slot))
    return true
  }

  public func load(_ slot: WorkspaceVisibilityProfileSlot) -> Set<GlassID>? {
    guard let values = defaults.array(forKey: key(slot)) as? [String],
      !values.isEmpty, values.count <= Self.maximumMembers
    else {
      return nil
    }
    let ids = values.compactMap(UUID.init(uuidString:))
    guard ids.count == values.count, Set(ids).count == ids.count else {
      return nil
    }
    return Set(ids.map { GlassID(rawValue: $0) })
  }

  public func name(_ slot: WorkspaceVisibilityProfileSlot) -> String? {
    guard let value = defaults.object(forKey: nameKey(slot)) as? String,
      let normalized = Self.normalizedName(value), !normalized.isEmpty
    else {
      return nil
    }
    return normalized
  }

  /// A blank name restores the localized numbered slot label.
  /// Names are display-only; membership and slot identity never change.
  public func setDisplayName(_ slot: WorkspaceVisibilityProfileSlot, to input: String) -> Bool {
    guard let value = Self.normalizedName(input) else {
      return false
    }
    if value.isEmpty {
      defaults.removeObject(forKey: nameKey(slot))
    } else {
      defaults.set(value, forKey: nameKey(slot))
    }
    return true
  }

  private static func normalizedName(_ input: String) -> String? {
    guard input.utf8.count <= maximumNameBytes,
      !input.unicodeScalars.contains(where: {
        CharacterSet.controlCharacters.contains($0) || CharacterSet.newlines.contains($0)
      })
    else {
      return nil
    }
    let value = input.trimmingCharacters(in: .whitespaces)
    return value.count <= maximumNameCharacters ? value : nil
  }

  private func nameKey(_ slot: WorkspaceVisibilityProfileSlot) -> String {
    keyPrefix + "name." + String(slot.rawValue)
  }

  private func key(_ slot: WorkspaceVisibilityProfileSlot) -> String {
    keyPrefix + String(slot.rawValue)
  }
}
