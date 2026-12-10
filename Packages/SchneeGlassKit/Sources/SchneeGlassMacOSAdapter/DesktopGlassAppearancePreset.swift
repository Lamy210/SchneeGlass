import SchneeGlassDomain

/// Built-in combinations only. The existing appearance preferences remain
/// authoritative; selecting a preset creates a draft, not a persistent theme ID.
public enum DesktopGlassAppearancePreset: CaseIterable, Sendable {
  case frost
  case aurora
  case midnight
  case rose
  case solid

  public var material: GlassBackgroundMaterial {
    switch self {
    case .frost: .regular
    case .aurora: .auroraGradient
    case .midnight: .midnightGradient
    case .rose: .roseGradient
    case .solid: .solid
    }
  }

  public var opacity: DesktopGlassOpacityPreset {
    switch self {
    case .frost: .eighty
    case .aurora, .midnight, .rose: .ninety
    case .solid: .full
    }
  }
}
