import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassMacOSAdapter

@Test
func backgroundMaterialPersistsIndependentlyAndResetsToDefault() throws {
  let suite = "BackgroundMaterialTests-\(UUID().uuidString)"
  let defaults = try #require(UserDefaults(suiteName: suite))
  defer { defaults.removePersistentDomain(forName: suite) }
  let first = GlassID()
  let second = GlassID()
  let store = DesktopGlassWindowPreferences(defaults: defaults)
  #expect(store.backgroundMaterial(for: first) == .regular)
  store.setBackgroundMaterial(.thin, for: first)
  store.setBackgroundMaterial(.solid, for: second)
  store.setOpacityPreset(.eighty, for: first)

  let restored = DesktopGlassWindowPreferences(defaults: defaults)
  #expect(restored.backgroundMaterial(for: first) == .thin)
  #expect(restored.backgroundMaterial(for: second) == .solid)
  restored.setBackgroundMaterial(.regular, for: first)
  #expect(restored.backgroundMaterial(for: first) == .regular)
  #expect(restored.opacityPreset(for: first) == .eighty)
  restored.removeBackgroundMaterial(for: second)
  #expect(restored.backgroundMaterial(for: second) == .regular)
  #expect(defaults.object(forKey: "desktopGlass.backgroundMaterialByID.v1") == nil)
}

@Test
func backgroundMaterialRejectsUnknownValuesAndPrunesRemovedGlasses() throws {
  let suite = "BackgroundMaterialTests-\(UUID().uuidString)"
  let defaults = try #require(UserDefaults(suiteName: suite))
  defer { defaults.removePersistentDomain(forName: suite) }
  let store = DesktopGlassWindowPreferences(defaults: defaults)
  let retained = GlassID()
  let removed = GlassID()
  let invalid = GlassID()
  defaults.set(
    [
      retained.rawValue.uuidString: "thick",
      removed.rawValue.uuidString: "thin",
      invalid.rawValue.uuidString: "unsupported",
      "invalid-id": "solid",
    ],
    forKey: "desktopGlass.backgroundMaterialByID.v1"
  )
  #expect(store.backgroundMaterial(for: invalid) == .regular)
  store.retainPreferences(onlyFor: [retained])
  #expect(store.backgroundMaterial(for: retained) == .thick)
  #expect(store.backgroundMaterial(for: removed) == .regular)
  #expect(defaults.dictionary(forKey: "desktopGlass.backgroundMaterialByID.v1")?.count == 1)
}
