import Foundation
import Testing

@testable import SchneeGlassMacOSAdapter

@Test
func selectedWallpaperReaderRejectsNonFileURLAndReadsBoundedFixture() async throws {
  let reader = SelectedWallpaperReader()
  let web = try #require(URL(string: "https://example.invalid/image.png"))
  await #expect(throws: SelectedWallpaperReadError.invalidURL) {
    try await reader.read(web)
  }
  let root = FileManager.default.temporaryDirectory
    .appendingPathComponent("wallpaper-fixture-\(UUID().uuidString)", isDirectory: true)
  defer { try? FileManager.default.removeItem(at: root) }
  try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
  let file = root.appendingPathComponent("fixture.png")
  let data = Data([1, 2, 3])
  try data.write(to: file)
  #expect(try await reader.read(file) == data)
  let link = root.appendingPathComponent("link.png")
  try FileManager.default.createSymbolicLink(at: link, withDestinationURL: file)
  await #expect(throws: SelectedWallpaperReadError.unavailable) {
    try await reader.read(link)
  }
  try Data(count: WallpaperImageNormalizer.maximumInputBytes + 1).write(to: file)
  await #expect(throws: SelectedWallpaperReadError.sizeLimit) {
    try await reader.read(file)
  }
}

@Test
func selectedWallpaperReaderChecksEmptyDirectoryAndExactLimit() async throws {
  let reader = SelectedWallpaperReader()
  let root = FileManager.default.temporaryDirectory
    .appendingPathComponent("wallpaper-boundary-\(UUID().uuidString)", isDirectory: true)
  defer { try? FileManager.default.removeItem(at: root) }
  try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
  await #expect(throws: SelectedWallpaperReadError.notRegularFile) {
    try await reader.read(root)
  }
  let file = root.appendingPathComponent("fixture.png")
  try Data().write(to: file)
  await #expect(throws: SelectedWallpaperReadError.sizeLimit) {
    try await reader.read(file)
  }
  let data = Data(count: WallpaperImageNormalizer.maximumInputBytes)
  try data.write(to: file)
  #expect(try await reader.read(file) == data)
}
