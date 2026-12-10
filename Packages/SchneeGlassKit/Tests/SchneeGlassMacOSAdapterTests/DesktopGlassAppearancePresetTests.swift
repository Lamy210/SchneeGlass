import SchneeGlassDomain
import Testing

@testable import SchneeGlassMacOSAdapter

@Test
func builtInAppearancePresetsUseExistingSupportedValues() {
  #expect(DesktopGlassAppearancePreset.allCases.count == 5)
  #expect(
    DesktopGlassAppearancePreset.allCases.map(\.material) == [
      .regular, .auroraGradient, .midnightGradient, .roseGradient, .solid,
    ])
  #expect(
    DesktopGlassAppearancePreset.allCases.map(\.opacity) == [
      .eighty, .ninety, .ninety, .ninety, .full,
    ])
}
