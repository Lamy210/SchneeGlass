import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassMacOSAdapter

@Test
func wallpaperReferencesRestoreIndependentlyAndRespectCapacity() throws {
  let suite = "WallpaperReferences-\(UUID().uuidString)"
  let defaults = try #require(UserDefaults(suiteName: suite))
  defer { defaults.removePersistentDomain(forName: suite) }
  let preferences = DesktopGlassWindowPreferences(defaults: defaults)
  let pairs = (0..<4).map { _ in (GlassID(), UUID()) }
  let first = try #require(pairs.first)
  #expect(preferences.wallpaperAssetID(for: first.0) == nil)
  for (id, asset) in pairs {
    #expect(preferences.setWallpaperAssetID(asset, for: id))
  }
  #expect(!preferences.setWallpaperAssetID(UUID(), for: GlassID()))
  let restored = DesktopGlassWindowPreferences(defaults: defaults)
  #expect(restored.wallpaperAssetID(for: first.0) == first.1)
  restored.retainPreferences(onlyFor: [first.0])
  #expect(restored.wallpaperAssetIDs() == [first.0: first.1])
  #expect(restored.setWallpaperAssetID(nil, for: first.0))
  #expect(restored.wallpaperAssetIDs().isEmpty)
}

@Test
func wallpaperReferencesRejectMalformedValuesAndPreserveOtherPreferences() throws {
  let suite = "WallpaperRecovery-\(UUID().uuidString)"
  let defaults = try #require(UserDefaults(suiteName: suite))
  defer { defaults.removePersistentDomain(forName: suite) }
  let id = GlassID()
  let asset = UUID()
  defaults.set(
    [id.rawValue.uuidString: asset.uuidString, "invalid-id": "invalid-asset"],
    forKey: "desktopGlass.wallpaperAssetByID.v1")
  let preferences = DesktopGlassWindowPreferences(defaults: defaults)
  preferences.setOpacityPreset(.eighty, for: id)
  #expect(preferences.wallpaperAssetIDs() == [id: asset])
  preferences.retainPreferences(onlyFor: [id])
  #expect(preferences.opacityPreset(for: id) == .eighty)
  #expect(preferences.wallpaperAssetID(for: id) == asset)
}

@Test
func appearanceSelectionPreservesWallpaperUnlessMaterialChanges() throws {
  let suite = "AppearanceWallpaper-\(UUID().uuidString)"
  let defaults = try #require(UserDefaults(suiteName: suite))
  defer { defaults.removePersistentDomain(forName: suite) }
  let preferences = DesktopGlassWindowPreferences(defaults: defaults)
  let id = GlassID()
  let other = GlassID()
  let asset = UUID()
  let otherAsset = UUID()
  #expect(preferences.setWallpaperAssetID(asset, for: id))
  #expect(preferences.setWallpaperAssetID(otherAsset, for: other))
  #expect(!preferences.applyAppearanceSelection(material: .regular, opacity: .full, for: id))
  #expect(!preferences.applyAppearanceSelection(material: .regular, opacity: .eighty, for: id))
  let restored = DesktopGlassWindowPreferences(defaults: defaults)
  #expect(restored.wallpaperAssetID(for: id) == asset)
  #expect(restored.opacityPreset(for: id) == .eighty)
  #expect(restored.applyAppearanceSelection(material: .thin, opacity: .eighty, for: id))
  #expect(restored.wallpaperAssetID(for: id) == nil)
  #expect(restored.wallpaperAssetID(for: other) == otherAsset)
  #expect(restored.backgroundMaterial(for: id) == .thin)
}

@Test
func wallpaperScalingPersistsPerGlassAndRetainsOnlyCurrentIDs() throws {
  let suite = "WallpaperScaling-\(UUID().uuidString)"
  let defaults = try #require(UserDefaults(suiteName: suite))
  defer { defaults.removePersistentDomain(forName: suite) }
  let preferences = DesktopGlassWindowPreferences(defaults: defaults)
  let a = GlassID()
  let b = GlassID()
  #expect(preferences.wallpaperScaling(for: a) == .fill)
  preferences.setWallpaperScaling(.fit, for: a)
  preferences.setWallpaperScaling(.fit, for: b)
  let restored = DesktopGlassWindowPreferences(defaults: defaults)
  #expect(restored.wallpaperScaling(for: a) == .fit)
  restored.retainPreferences(onlyFor: [a])
  #expect(restored.wallpaperScaling(for: a) == .fit)
  #expect(restored.wallpaperScaling(for: b) == .fill)
  restored.setWallpaperScaling(.fill, for: a)
  #expect(restored.wallpaperScaling(for: a) == .fill)
}
