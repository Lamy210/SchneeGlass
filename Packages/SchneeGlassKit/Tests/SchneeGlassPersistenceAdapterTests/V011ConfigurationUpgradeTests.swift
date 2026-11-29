import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassPersistenceAdapter

// Frozen schema-v1 shape from the published v0.1.1 tag (cf942622).
// Synthetic bookmark bytes, names and paths; not a real security-scoped bookmark.
private let v011Configuration = Data(
  """
  {
    "schemaVersion": 1,
    "glasses": [
      {
        "id": {"rawValue": "73D9E73A-4833-48CB-A97B-C9B44E87A7B9"},
        "title": "資料",
        "source": {
          "bookmarkData": "b25l",
          "lastKnownPath": "/tmp/schneeglass-example-one",
          "persistentIdentity": {
            "volumeUUIDString": "58F0D944-7AE3-4B65-B918-29C31B7A06CB",
            "documentIdentifier": 8123
          }
        },
        "placement": {"x": -50, "y": 80, "width": 360, "height": 260, "displayHint": "fixture"},
        "showOnAllSpaces": true,
        "createdAt": 123.5
      },
      {
        "id": {"rawValue": "7C5FAF86-6957-43DA-905A-98DD06D7A2C3"},
        "title": "Archive",
        "source": {
          "bookmarkData": "dHdv",
          "lastKnownPath": "/tmp/schneeglass-example-two"
        },
        "placement": {"x": 40, "y": 20, "width": 240, "height": 160},
        "showOnAllSpaces": false,
        "createdAt": 456.25
      }
    ]
  }
  """.utf8
)

@Test
func v011ConfigurationSurvivesFirstSaveBackupAndExplicitRestore() async throws {
  let root = FileManager.default.temporaryDirectory.appendingPathComponent(
    "schneeglass-v011-upgrade-\(UUID().uuidString)", isDirectory: true)
  let directory = root.appendingPathComponent("Configuration", isDirectory: true)
  try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
  defer { try? FileManager.default.removeItem(at: root) }
  let current = directory.appendingPathComponent("config.json")
  try v011Configuration.write(to: current)

  let firstID = try #require(UUID(uuidString: "73D9E73A-4833-48CB-A97B-C9B44E87A7B9"))
  let secondID = try #require(UUID(uuidString: "7C5FAF86-6957-43DA-905A-98DD06D7A2C3"))
  let first = try GlassConfiguration(
    id: GlassID(rawValue: firstID), title: "資料",
    source: FolderSource(
      bookmarkData: Data("one".utf8), lastKnownPath: "/tmp/schneeglass-example-one",
      persistentIdentity: PersistentFolderIdentity(
        volumeUUIDString: "58F0D944-7AE3-4B65-B918-29C31B7A06CB", documentIdentifier: 8123)),
    placement: GlassPlacement(x: -50, y: 80, displayHint: "fixture"),
    showOnAllSpaces: true, createdAt: Date(timeIntervalSinceReferenceDate: 123.5))
  let second = try GlassConfiguration(
    id: GlassID(rawValue: secondID), title: "Archive",
    source: FolderSource(
      bookmarkData: Data("two".utf8), lastKnownPath: "/tmp/schneeglass-example-two"),
    placement: GlassPlacement(x: 40, y: 20, width: 240, height: 160),
    showOnAllSpaces: false, createdAt: Date(timeIntervalSinceReferenceDate: 456.25))
  let expected = [first, second]
  let store = JSONConfigurationStore(baseDirectory: root)
  #expect(try await store.load() == expected)
  #expect(try Data(contentsOf: current) == v011Configuration)
  #expect(try await store.availableBackups().isEmpty)

  let renamed = try GlassConfiguration(
    id: first.id, title: "更新後", source: first.source, placement: first.placement,
    showOnAllSpaces: first.showOnAllSpaces, createdAt: first.createdAt)
  let updated = [renamed, second]
  try await store.save(updated)
  let restarted = JSONConfigurationStore(baseDirectory: root)
  #expect(try await restarted.load() == updated)
  let backups = try await restarted.availableBackups()
  #expect(backups.count == 1)
  let backup = try #require(backups.first)
  let backupURL = directory.appendingPathComponent("Backups", isDirectory: true)
    .appendingPathComponent(backup.id)
  #expect(try Data(contentsOf: backupURL) == v011Configuration)

  let restored = try await restarted.restoreBackup(id: backup.id)
  #expect(restored == expected)
  #expect(try Data(contentsOf: current) == v011Configuration)
  let restoredStore = JSONConfigurationStore(baseDirectory: root)
  #expect(try await restoredStore.load() == expected)
  #expect(try await restoredStore.availableBackups().count == 2)
}
