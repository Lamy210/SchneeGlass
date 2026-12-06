import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassMacOSAdapter

@Test
func gradientPresetsPersistAndRetainIndependentOpacity() throws {
  let suite = "GradientPreferences-\(UUID().uuidString)"
  let defaults = try #require(UserDefaults(suiteName: suite))
  defer { defaults.removePersistentDomain(forName: suite) }
  let id = GlassID()
  let prefs = DesktopGlassWindowPreferences(defaults: defaults)
  prefs.setOpacityPreset(.eighty, for: id)
  for material in [
    GlassBackgroundMaterial.auroraGradient, .midnightGradient, .roseGradient,
  ] {
    prefs.setBackgroundMaterial(material, for: id)
    let restored = DesktopGlassWindowPreferences(defaults: defaults)
    #expect(restored.backgroundMaterial(for: id) == material)
    #expect(restored.opacityPreset(for: id) == .eighty)
  }
}
