import Foundation
import SchneeGlassDomain

public final class DesktopGlassWindowPreferences {
  private let defaults: UserDefaults
  private let lockedPositionKey: String
  private let keepOnTopKey: String
  private let opacityKey: String
  private let backgroundMaterialKey: String
  private let wallpaperAssetKey: String
  private let wallpaperFitKey: String
  private let compactFileTilesKey: String
  private let fileSortKey: String
  private let foldersFirstKey: String
  private let listDisplayKey: String

  public init(
    defaults: UserDefaults = .standard,
    lockedPositionKey: String = "desktopGlass.lockedPositionIDs.v1",
    keepOnTopKey: String = "desktopGlass.keepOnTopIDs.v1",
    opacityKey: String = "desktopGlass.opacityByID.v1",
    backgroundMaterialKey: String = "desktopGlass.backgroundMaterialByID.v1",
    compactFileTilesKey: String = "desktopGlass.compactFileTileIDs.v1",
    fileSortKey: String = "desktopGlass.fileSortByID.v1",
    foldersFirstKey: String = "desktopGlass.foldersFirstIDs.v1",
    listDisplayKey: String = "desktopGlass.listDisplayIDs.v1",
    wallpaperAssetKey: String = "desktopGlass.wallpaperAssetByID.v1",
    wallpaperFitKey: String = "desktopGlass.wallpaperFitIDs.v1"
  ) {
    self.defaults = defaults
    self.lockedPositionKey = lockedPositionKey
    self.keepOnTopKey = keepOnTopKey
    self.opacityKey = opacityKey
    self.backgroundMaterialKey = backgroundMaterialKey
    self.compactFileTilesKey = compactFileTilesKey
    self.fileSortKey = fileSortKey
    self.foldersFirstKey = foldersFirstKey
    self.listDisplayKey = listDisplayKey
    self.wallpaperAssetKey = wallpaperAssetKey
    self.wallpaperFitKey = wallpaperFitKey
  }

  public func isPositionLocked(for glassID: GlassID) -> Bool {
    lockedPositionIDs().contains(glassID.rawValue)
  }

  public func setPositionLocked(_ isLocked: Bool, for glassID: GlassID) {
    var lockedIDs = lockedPositionIDs()
    if isLocked {
      lockedIDs.insert(glassID.rawValue)
    } else {
      lockedIDs.remove(glassID.rawValue)
    }
    persist(lockedIDs, forKey: lockedPositionKey)
  }

  public func removePositionLock(for glassID: GlassID) {
    var lockedIDs = lockedPositionIDs()
    guard lockedIDs.remove(glassID.rawValue) != nil else {
      return
    }
    persist(lockedIDs, forKey: lockedPositionKey)
  }

  public func keepsOnTop(_ glassID: GlassID) -> Bool {
    storedGlassIDs(forKey: keepOnTopKey).contains(glassID.rawValue)
  }

  public func setKeepsOnTop(_ keepsOnTop: Bool, for glassID: GlassID) {
    var glassIDs = storedGlassIDs(forKey: keepOnTopKey)
    if keepsOnTop {
      glassIDs.insert(glassID.rawValue)
    } else {
      glassIDs.remove(glassID.rawValue)
    }
    persist(glassIDs, forKey: keepOnTopKey)
  }

  public func removeKeepOnTop(for glassID: GlassID) {
    var glassIDs = storedGlassIDs(forKey: keepOnTopKey)
    guard glassIDs.remove(glassID.rawValue) != nil else {
      return
    }
    persist(glassIDs, forKey: keepOnTopKey)
  }

  public func opacityPreset(for glassID: GlassID) -> DesktopGlassOpacityPreset {
    guard let rawValue = storedOpacityValues()[glassID.rawValue.uuidString],
      let preset = DesktopGlassOpacityPreset(rawValue: rawValue)
    else {
      return .full
    }
    return preset
  }

  public func setOpacityPreset(
    _ preset: DesktopGlassOpacityPreset,
    for glassID: GlassID
  ) {
    var stored = storedOpacityValues()
    if preset == .full {
      stored.removeValue(forKey: glassID.rawValue.uuidString)
    } else {
      stored[glassID.rawValue.uuidString] = preset.rawValue
    }
    persistOpacityValues(stored)
  }

  public func removeOpacityPreset(for glassID: GlassID) {
    var stored = storedOpacityValues()
    guard stored.removeValue(forKey: glassID.rawValue.uuidString) != nil else {
      return
    }
    persistOpacityValues(stored)
  }

  public func backgroundMaterial(for glassID: GlassID) -> GlassBackgroundMaterial {
    storedBackgroundMaterials()[glassID.rawValue.uuidString] ?? .regular
  }

  public func setBackgroundMaterial(_ material: GlassBackgroundMaterial, for glassID: GlassID) {
    var stored = storedBackgroundMaterials()
    stored[glassID.rawValue.uuidString] = material == .regular ? nil : material
    persistBackgroundMaterials(stored)
  }

  /// Opacity-only changes preserve the current wallpaper reference. Changing
  /// the material explicitly replaces it; the caller clears any in-memory image.
  @discardableResult
  public func applyAppearanceSelection(
    material: GlassBackgroundMaterial, opacity: DesktopGlassOpacityPreset, for glassID: GlassID
  ) -> Bool {
    let replacesWallpaper = backgroundMaterial(for: glassID) != material
    if replacesWallpaper {
      setWallpaperAssetID(nil, for: glassID)
      setBackgroundMaterial(material, for: glassID)
    }
    if opacityPreset(for: glassID) != opacity {
      setOpacityPreset(opacity, for: glassID)
    }
    return replacesWallpaper
  }

  public func removeBackgroundMaterial(for glassID: GlassID) {
    var stored = storedBackgroundMaterials()
    guard stored.removeValue(forKey: glassID.rawValue.uuidString) != nil else {
      return
    }
    persistBackgroundMaterials(stored)
  }

  public func usesCompactFileTiles(for glassID: GlassID) -> Bool {
    storedGlassIDs(forKey: compactFileTilesKey).contains(glassID.rawValue)
  }

  public func setUsesCompactFileTiles(
    _ usesCompactFileTiles: Bool,
    for glassID: GlassID
  ) {
    var glassIDs = storedGlassIDs(forKey: compactFileTilesKey)
    if usesCompactFileTiles {
      glassIDs.insert(glassID.rawValue)
    } else {
      glassIDs.remove(glassID.rawValue)
    }
    persist(glassIDs, forKey: compactFileTilesKey)
  }

  public func removeCompactFileTiles(for glassID: GlassID) {
    var glassIDs = storedGlassIDs(forKey: compactFileTilesKey)
    guard glassIDs.remove(glassID.rawValue) != nil else {
      return
    }
    persist(glassIDs, forKey: compactFileTilesKey)
  }

  public func fileSortPreference(for glassID: GlassID) -> DesktopGlassFileSortPreference {
    storedFileSortValues()[glassID.rawValue.uuidString] ?? .nameAscending
  }

  public func setFileSortPreference(
    _ preference: DesktopGlassFileSortPreference,
    for glassID: GlassID
  ) {
    var stored = storedFileSortValues()
    if preference == .nameAscending {
      stored.removeValue(forKey: glassID.rawValue.uuidString)
    } else {
      stored[glassID.rawValue.uuidString] = preference
    }
    persistFileSortValues(stored)
  }

  public func removeFileSortPreference(for glassID: GlassID) {
    var stored = storedFileSortValues()
    guard stored.removeValue(forKey: glassID.rawValue.uuidString) != nil else {
      return
    }
    persistFileSortValues(stored)
  }

  public func putsFoldersFirst(for glassID: GlassID) -> Bool {
    storedGlassIDs(forKey: foldersFirstKey).contains(glassID.rawValue)
  }

  public func setFoldersFirst(
    _ foldersFirst: Bool,
    for glassID: GlassID
  ) {
    var glassIDs = storedGlassIDs(forKey: foldersFirstKey)
    if foldersFirst {
      glassIDs.insert(glassID.rawValue)
    } else {
      glassIDs.remove(glassID.rawValue)
    }
    persist(glassIDs, forKey: foldersFirstKey)
  }

  public func removeFoldersFirst(for glassID: GlassID) {
    var glassIDs = storedGlassIDs(forKey: foldersFirstKey)
    guard glassIDs.remove(glassID.rawValue) != nil else {
      return
    }
    persist(glassIDs, forKey: foldersFirstKey)
  }

  public func usesListDisplay(for glassID: GlassID) -> Bool {
    storedGlassIDs(forKey: listDisplayKey).contains(glassID.rawValue)
  }

  public func setUsesListDisplay(_ usesListDisplay: Bool, for glassID: GlassID) {
    var glassIDs = storedGlassIDs(forKey: listDisplayKey)
    if usesListDisplay {
      glassIDs.insert(glassID.rawValue)
    } else {
      glassIDs.remove(glassID.rawValue)
    }
    persist(glassIDs, forKey: listDisplayKey)
  }

  public func wallpaperScaling(for glassID: GlassID) -> GlassWallpaperScaling {
    storedGlassIDs(forKey: wallpaperFitKey).contains(glassID.rawValue) ? .fit : .fill
  }

  public func setWallpaperScaling(_ scaling: GlassWallpaperScaling, for glassID: GlassID) {
    var ids = storedGlassIDs(forKey: wallpaperFitKey)
    if scaling == .fit {
      ids.insert(glassID.rawValue)
    } else {
      ids.remove(glassID.rawValue)
    }
    persist(ids, forKey: wallpaperFitKey)
  }

  public static let maximumWallpaperReferences = 4

  public func wallpaperAssetIDs() -> [GlassID: UUID] {
    guard let raw = defaults.dictionary(forKey: wallpaperAssetKey),
      raw.count <= Self.maximumWallpaperReferences
    else {
      return [:]
    }
    var result: [GlassID: UUID] = [:]
    for (key, value) in raw {
      guard let id = UUID(uuidString: key), let string = value as? String,
        let asset = UUID(uuidString: string)
      else {
        continue
      }
      result[GlassID(rawValue: id)] = asset
    }
    return result
  }

  public func wallpaperAssetID(for glassID: GlassID) -> UUID? {
    wallpaperAssetIDs()[glassID]
  }

  @discardableResult
  public func setWallpaperAssetID(_ asset: UUID?, for glassID: GlassID) -> Bool {
    var references = wallpaperAssetIDs()
    references[glassID] = asset
    guard references.count <= Self.maximumWallpaperReferences else {
      return false
    }
    persistWallpaperReferences(references)
    return true
  }

  private func persistWallpaperReferences(_ references: [GlassID: UUID]) {
    let values = Dictionary(
      uniqueKeysWithValues: references.map {
        ($0.key.rawValue.uuidString, $0.value.uuidString)
      })
    defaults.set(values, forKey: wallpaperAssetKey)
  }

  public func retainPreferences(onlyFor glassIDs: Set<GlassID>) {
    let references = wallpaperAssetIDs().filter { glassIDs.contains($0.key) }
    if references != wallpaperAssetIDs() {
      persistWallpaperReferences(references)
    }
    let retainedIDs = Set(glassIDs.map(\.rawValue))
    persist(
      storedGlassIDs(forKey: wallpaperFitKey).intersection(retainedIDs), forKey: wallpaperFitKey)

    persist(
      lockedPositionIDs().intersection(retainedIDs),
      forKey: lockedPositionKey
    )
    persist(
      storedGlassIDs(forKey: keepOnTopKey).intersection(retainedIDs),
      forKey: keepOnTopKey
    )

    let retainedOpacityValues = storedOpacityValues().filter { key, _ in
      guard let id = UUID(uuidString: key) else {
        return false
      }
      return retainedIDs.contains(id)
    }
    persistOpacityValues(retainedOpacityValues)

    let retainedMaterials = storedBackgroundMaterials().filter { key, _ in
      guard let id = UUID(uuidString: key) else {
        return false
      }
      return retainedIDs.contains(id)
    }
    persistBackgroundMaterials(retainedMaterials)

    persist(
      storedGlassIDs(forKey: compactFileTilesKey).intersection(retainedIDs),
      forKey: compactFileTilesKey
    )

    let retainedFileSortValues = storedFileSortValues().filter { key, _ in
      guard let id = UUID(uuidString: key) else {
        return false
      }
      return retainedIDs.contains(id)
    }
    persistFileSortValues(retainedFileSortValues)

    persist(
      storedGlassIDs(forKey: foldersFirstKey).intersection(retainedIDs),
      forKey: foldersFirstKey
    )
    persist(
      storedGlassIDs(forKey: listDisplayKey).intersection(retainedIDs),
      forKey: listDisplayKey
    )
  }

  private func storedFileSortValues() -> [String: DesktopGlassFileSortPreference] {
    guard let stored = defaults.dictionary(forKey: fileSortKey) else {
      return [:]
    }

    var result: [String: DesktopGlassFileSortPreference] = [:]
    for (key, value) in stored {
      guard UUID(uuidString: key) != nil,
        let rawValue = value as? String,
        let preference = DesktopGlassFileSortPreference(rawValue: rawValue)
      else {
        continue
      }
      result[key] = preference
    }
    return result
  }

  private func persistFileSortValues(
    _ values: [String: DesktopGlassFileSortPreference]
  ) {
    guard !values.isEmpty else {
      defaults.removeObject(forKey: fileSortKey)
      return
    }
    defaults.set(
      values.mapValues(\.rawValue),
      forKey: fileSortKey
    )
  }

  private func storedBackgroundMaterials() -> [String: GlassBackgroundMaterial] {
    guard let stored = defaults.dictionary(forKey: backgroundMaterialKey) else {
      return [:]
    }

    var result: [String: GlassBackgroundMaterial] = [:]
    for (key, value) in stored {
      guard UUID(uuidString: key) != nil,
        let rawValue = value as? String,
        let material = GlassBackgroundMaterial(rawValue: rawValue)
      else {
        continue
      }
      result[key] = material
    }
    return result
  }

  private func persistBackgroundMaterials(_ values: [String: GlassBackgroundMaterial]) {
    guard !values.isEmpty else {
      defaults.removeObject(forKey: backgroundMaterialKey)
      return
    }
    defaults.set(values.mapValues(\.rawValue), forKey: backgroundMaterialKey)
  }

  private func storedOpacityValues() -> [String: Double] {
    guard let stored = defaults.dictionary(forKey: opacityKey) else {
      return [:]
    }

    var result: [String: Double] = [:]
    for (key, value) in stored {
      guard UUID(uuidString: key) != nil,
        let number = value as? NSNumber
      else {
        continue
      }
      let rawValue = number.doubleValue
      guard DesktopGlassOpacityPreset(rawValue: rawValue) != nil else {
        continue
      }
      result[key] = rawValue
    }
    return result
  }

  private func persistOpacityValues(_ values: [String: Double]) {
    guard !values.isEmpty else {
      defaults.removeObject(forKey: opacityKey)
      return
    }
    defaults.set(values, forKey: opacityKey)
  }

  private func lockedPositionIDs() -> Set<UUID> {
    storedGlassIDs(forKey: lockedPositionKey)
  }

  private func storedGlassIDs(forKey key: String) -> Set<UUID> {
    guard let stored = defaults.array(forKey: key) as? [String] else {
      return []
    }
    return Set(stored.compactMap(UUID.init(uuidString:)))
  }

  private func persist(_ glassIDs: Set<UUID>, forKey key: String) {
    guard !glassIDs.isEmpty else {
      defaults.removeObject(forKey: key)
      return
    }
    defaults.set(
      glassIDs.map(\.uuidString).sorted(),
      forKey: key
    )
  }
}
