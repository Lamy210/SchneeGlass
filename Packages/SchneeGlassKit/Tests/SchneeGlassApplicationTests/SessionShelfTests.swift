import FileDomain
import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassApplication

private func shelfItem(
  _ name: String, resource: String? = "fixture-file", kind: FileKind = .regular
) -> GlassItem {
  let url = URL(fileURLWithPath: "/tmp/shelf-fixture").appendingPathComponent(name)
  return GlassItem(
    id: FileIdentity(resourceIdentifier: resource, standardizedURL: url),
    url: url, displayName: name, kind: kind, isHidden: false)
}

private func shelfSnapshot(
  _ items: [GlassItem], rootResource: String? = "fixture-root"
) -> FolderSnapshot {
  FolderSnapshot(
    folderIdentity: FolderIdentity(
      resourceIdentifier: rootResource,
      standardizedURL: URL(fileURLWithPath: "/tmp/shelf-fixture", isDirectory: true)),
    items: items, isTruncated: false, generation: 1)
}

@Test
func sessionShelfKeepsUniqueReferencesAndRejectsStaleIdentity() throws {
  var shelf = SessionShelf()
  let glass = GlassID()
  let item = shelfItem("fixture.txt")
  let snapshot = shelfSnapshot([item])
  try shelf.pin(glassID: glass, itemID: item.id, snapshot: snapshot)
  try shelf.pin(glassID: glass, itemID: item.id, snapshot: snapshot)
  #expect(shelf.references.count == 1)
  let reference = try #require(shelf.references.first)
  #expect(shelf.currentItem(for: reference, glassID: glass, snapshot: snapshot) == item)
  #expect(shelf.currentItem(for: reference, glassID: GlassID(), snapshot: snapshot) == nil)
  let replaced = shelfSnapshot([shelfItem("fixture.txt", resource: "new-file")])
  #expect(shelf.currentItem(for: reference, glassID: glass, snapshot: replaced) == nil)
  let newRoot = shelfSnapshot([item], rootResource: "new-root")
  #expect(shelf.currentItem(for: reference, glassID: glass, snapshot: newRoot) == nil)
  shelf.unpin(reference)
  #expect(shelf.currentItem(for: reference, glassID: glass, snapshot: snapshot) == nil)
}

@Test
func sessionShelfRejectsUnidentifiedNestedAndAmbiguousItems() throws {
  var shelf = SessionShelf()
  let glass = GlassID()
  let candidates = [
    shelfItem("no-id.txt", resource: nil), shelfItem("empty-id.txt", resource: ""),
    shelfItem("nested/fixture.txt"),
    shelfItem("link", kind: .symbolicLink), shelfItem("alias", kind: .alias),
  ]
  for item in candidates {
    #expect(throws: SessionShelfError.unavailableItem) {
      try shelf.pin(glassID: glass, itemID: item.id, snapshot: shelfSnapshot([item]))
    }
  }
  let valid = shelfItem("fixture.txt")
  #expect(throws: SessionShelfError.unavailableItem) {
    try shelf.pin(glassID: glass, itemID: valid.id, snapshot: shelfSnapshot([valid, valid]))
  }
  #expect(throws: SessionShelfError.unavailableItem) {
    try shelf.pin(
      glassID: glass, itemID: valid.id, snapshot: shelfSnapshot([valid], rootResource: nil))
  }
  #expect(throws: SessionShelfError.unavailableItem) {
    try shelf.pin(
      glassID: glass, itemID: valid.id, snapshot: shelfSnapshot([valid], rootResource: ""))
  }
  let conflicting = shelfItem("fixture.txt", resource: "another-file")
  #expect(throws: SessionShelfError.unavailableItem) {
    try shelf.pin(
      glassID: glass, itemID: valid.id, snapshot: shelfSnapshot([valid, conflicting]))
  }
  #expect(shelf.references.isEmpty)
}

@Test
func sessionShelfBoundsMembershipWithoutEviction() throws {
  var shelf = SessionShelf()
  let glass = GlassID()
  let items = (0...SessionShelf.maximumReferences).map {
    shelfItem("fixture-\($0).txt", resource: "fixture-\($0)")
  }
  let snapshot = shelfSnapshot(items)
  for item in items.prefix(SessionShelf.maximumReferences) {
    try shelf.pin(glassID: glass, itemID: item.id, snapshot: snapshot)
  }
  let before = shelf.references
  let extra = try #require(items.last)
  #expect(throws: SessionShelfError.capacityReached) {
    try shelf.pin(glassID: glass, itemID: extra.id, snapshot: snapshot)
  }
  #expect(shelf.references == before)
  shelf.clear()
  #expect(shelf.references.isEmpty)
}
