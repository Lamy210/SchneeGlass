import Foundation
import SchneeGlassPersistenceAdapter
import Testing

private func wallpaperStorageRoot() -> URL {
  FileManager.default.temporaryDirectory
    .appendingPathComponent("schneeglass-wallpaper-\(UUID().uuidString)", isDirectory: true)
}

// Opaque normalized-data stand-in; decoding is covered by the image adapter.
private let wallpaperStorageFixture = Data([137, 80, 78, 71, 13, 10, 26, 10, 1])

@Test
func wallpaperAssetStoreRoundTripsAndRejectsOverCapacity() async throws {
  let root = wallpaperStorageRoot()
  defer { try? FileManager.default.removeItem(at: root) }
  let store = WallpaperAssetStore(applicationSupportRoot: root)
  var ids: Set<UUID> = []
  for _ in 0..<WallpaperAssetStore.maximumAssets {
    let id = try await store.insert(normalizedPNG: wallpaperStorageFixture)
    #expect(ids.insert(id).inserted)
    #expect(try await store.load(id: id) == wallpaperStorageFixture)
  }
  await #expect(throws: WallpaperAssetStoreError.capacityReached) {
    try await store.insert(normalizedPNG: wallpaperStorageFixture)
  }
  let restored = WallpaperAssetStore(applicationSupportRoot: root)
  for id in ids {
    #expect(try await restored.load(id: id) == wallpaperStorageFixture)
  }
  #expect(try await restored.load(id: UUID()) == nil)
}

@Test
func wallpaperAssetStoreRejectsInvalidBytes() async {
  let root = wallpaperStorageRoot()
  defer { try? FileManager.default.removeItem(at: root) }
  let store = WallpaperAssetStore(applicationSupportRoot: root)
  await #expect(throws: WallpaperAssetStoreError.invalidPayload) {
    try await store.insert(normalizedPNG: Data("not a PNG".utf8))
  }
  await #expect(throws: WallpaperAssetStoreError.invalidPayload) {
    try await store.insert(normalizedPNG: Data(count: WallpaperAssetStore.maximumAssetBytes + 1))
  }
}

@Test
func wallpaperAssetStoreRejectsSymlinkedDirectoryAndLeaf() async throws {
  let root = wallpaperStorageRoot()
  defer { try? FileManager.default.removeItem(at: root) }
  let external = root.appendingPathComponent("external", isDirectory: true)
  let appearance = root.appendingPathComponent("Appearance", isDirectory: true)
  let wallpapers = appearance.appendingPathComponent("Wallpapers", isDirectory: true)
  let manager = FileManager.default
  try manager.createDirectory(at: external, withIntermediateDirectories: true)
  try manager.createDirectory(at: appearance, withIntermediateDirectories: true)
  try manager.createSymbolicLink(at: wallpapers, withDestinationURL: external)
  let store = WallpaperAssetStore(applicationSupportRoot: root)
  await #expect(throws: WallpaperAssetStoreError.unsafeStorage) {
    try await store.insert(normalizedPNG: wallpaperStorageFixture)
  }
  #expect(try manager.contentsOfDirectory(atPath: external.path).isEmpty)

  try manager.removeItem(at: wallpapers)
  try manager.createDirectory(at: wallpapers, withIntermediateDirectories: true)
  let id = UUID()
  let original = external.appendingPathComponent("original.png")
  let leaf = wallpapers.appendingPathComponent(id.uuidString.lowercased() + ".png")
  try wallpaperStorageFixture.write(to: original)
  try manager.createSymbolicLink(at: leaf, withDestinationURL: original)
  await #expect(throws: WallpaperAssetStoreError.unsafeStorage) {
    try await store.load(id: id)
  }
  #expect(try Data(contentsOf: original) == wallpaperStorageFixture)
}

@Test
func wallpaperAssetReuseWorksAtCapacityWithoutReplacingOtherAssets() async throws {
  let root = wallpaperStorageRoot()
  defer { try? FileManager.default.removeItem(at: root) }
  let store = WallpaperAssetStore(applicationSupportRoot: root)
  let first = try await store.insertOrReuse(normalizedPNG: wallpaperStorageFixture)
  #expect(try await store.insertOrReuse(normalizedPNG: wallpaperStorageFixture) == first)
  var expected: [UUID: Data] = [first: wallpaperStorageFixture]
  for index in 1..<WallpaperAssetStore.maximumAssets {
    var bytes = wallpaperStorageFixture
    bytes.append(UInt8(index))
    let id = try await store.insert(normalizedPNG: bytes)
    expected[id] = bytes
  }
  #expect(expected.count == WallpaperAssetStore.maximumAssets)
  let restored = WallpaperAssetStore(applicationSupportRoot: root)
  #expect(try await restored.insertOrReuse(normalizedPNG: wallpaperStorageFixture) == first)
  var different = wallpaperStorageFixture
  different.append(255)
  await #expect(throws: WallpaperAssetStoreError.capacityReached) {
    try await restored.insertOrReuse(normalizedPNG: different)
  }
  for (id, bytes) in expected {
    #expect(try await restored.load(id: id) == bytes)
  }
}

@Test
func wallpaperAssetReuseDoesNotAdoptNoncanonicalNames() async throws {
  let root = wallpaperStorageRoot()
  defer { try? FileManager.default.removeItem(at: root) }
  let folder = root.appendingPathComponent("Appearance/Wallpapers", isDirectory: true)
  try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
  let unknown = folder.appendingPathComponent("unknown.png")
  try wallpaperStorageFixture.write(to: unknown)
  let store = WallpaperAssetStore(applicationSupportRoot: root)
  let id = try await store.insertOrReuse(normalizedPNG: wallpaperStorageFixture)
  #expect(try await store.load(id: id) == wallpaperStorageFixture)
  #expect(try Data(contentsOf: unknown) == wallpaperStorageFixture)
  #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).count == 2)
}
