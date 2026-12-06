/// Platform-independent vocabulary for the background of a Glass.
public enum GlassBackgroundMaterial: String, Codable, CaseIterable, Sendable {
  case regular
  case thin
  case thick
  case solid
  case auroraGradient
  case midnightGradient
  case roseGradient
}
