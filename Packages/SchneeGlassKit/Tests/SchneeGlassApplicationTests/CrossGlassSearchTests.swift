import FileDomain
import Foundation
import SchneeGlassDomain
import Testing

@testable import SchneeGlassApplication

private func searchRoot(_ id: String) -> FolderIdentity {
  FolderIdentity(
    resourceIdentifier: id,
    standardizedURL: URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
      .appendingPathComponent(id, isDirectory: true))
}

private func searchItem(
  _ name: String, in root: FolderIdentity, resource: String = "item", hidden: Bool = false
) -> GlassItem {
  let url = root.standardizedURL.appendingPathComponent(name)
  return GlassItem(
    id: FileIdentity(resourceIdentifier: resource, standardizedURL: url),
    url: url, displayName: name, kind: .regular, isHidden: hidden)
}

private func searchSource(
  _ id: GlassID, root: FolderIdentity, items: [GlassItem], truncated: Bool = false,
  generation: UInt64 = 1
) -> CrossGlassSearchSource {
  CrossGlassSearchSource(
    glassID: id,
    snapshot: FolderSnapshot(
      folderIdentity: root, items: items, isTruncated: truncated,
      observedAt: Date(timeIntervalSince1970: 1), generation: generation))
}

@Test
func crossGlassSearchUsesOnlyAuthorizedSnapshotsAndReportsPartial() throws {
  let a = GlassID()
  let b = GlassID()
  let rootA = searchRoot("fixture-a")
  let rootB = searchRoot("fixture-b")
  let first = searchSource(
    a, root: rootA,
    items: [searchItem("Report.txt", in: rootA), searchItem("other.txt", in: rootA)],
    truncated: true)
  let second = searchSource(
    b, root: rootB,
    items: [
      searchItem("report.md", in: rootB),
      searchItem("report-hidden", in: rootB, hidden: true),
    ])
  let all = try CrossGlassSearch.search([first, second], query: "report", authorizedIDs: [a, b])
  #expect(all.hits.map(\.displayName) == ["Report.txt", "report.md"])
  #expect(all.isPartial)
  let limited = try CrossGlassSearch.search([first, second], query: "report", authorizedIDs: [b])
  #expect(limited.hits.map(\.glassID) == [b])
  #expect(!limited.isPartial)
  let privateResult = try CrossGlassSearch.search(
    [first, second], query: "report", authorizedIDs: [a, b], privacyMode: true)
  #expect(privateResult.hits.isEmpty)
  #expect(!privateResult.isPartial)
}

@Test
func crossGlassSearchRevalidatesIdentityGenerationAndAuthorization() throws {
  let id = GlassID()
  let root = searchRoot("fixture-root")
  let item = searchItem("report.txt", in: root)
  let source = searchSource(id, root: root, items: [item])
  let result = try CrossGlassSearch.search([source], query: "report", authorizedIDs: [id])
  let hit = try #require(result.hits.first)
  #expect(CrossGlassSearch.currentItem(for: hit, source: source, authorizedIDs: [id]) == item)
  #expect(CrossGlassSearch.currentItem(for: hit, source: source, authorizedIDs: []) == nil)
  let replacement = searchSource(
    id, root: root, items: [searchItem("report.txt", in: root, resource: "replacement")])
  #expect(CrossGlassSearch.currentItem(for: hit, source: replacement, authorizedIDs: [id]) == nil)
  let later = searchSource(id, root: root, items: [item], generation: 2)
  #expect(CrossGlassSearch.currentItem(for: hit, source: later, authorizedIDs: [id]) == nil)
  #expect(
    CrossGlassSearch.currentItem(
      for: hit, source: source, authorizedIDs: [id], privacyMode: true) == nil)
}

@Test
func crossGlassSearchRejectsAmbiguousPathsAndEnforcesBounds() throws {
  let id = GlassID()
  let root = searchRoot("fixture-limits")
  let item = searchItem("report.txt", in: root)
  let ambiguous = searchSource(
    id, root: root, items: [item, searchItem("report.txt", in: root, resource: "duplicate")])
  let rejected = try CrossGlassSearch.search([ambiguous], query: "report", authorizedIDs: [id])
  #expect(rejected.hits.isEmpty)
  #expect(rejected.isPartial)
  let items = (0...CrossGlassSearch.maximumResults).map {
    searchItem("report-\($0).txt", in: root, resource: String($0))
  }
  let source = searchSource(id, root: root, items: items)
  let capped = try CrossGlassSearch.search([source], query: "report", authorizedIDs: [id])
  #expect(capped.hits.count == CrossGlassSearch.maximumResults)
  #expect(capped.isPartial)
  #expect(throws: CrossGlassSearchError.duplicateSource(id)) {
    try CrossGlassSearch.search([source, source], query: "report", authorizedIDs: [id])
  }
  #expect(throws: CrossGlassSearchError.invalidQuery) {
    try CrossGlassSearch.search(
      [source], query: String(repeating: "a", count: 257), authorizedIDs: [id])
  }
  let excessive = searchSource(
    id, root: root, items: Array(repeating: item, count: 501))
  #expect(throws: CrossGlassSearchError.snapshotLimitExceeded(id)) {
    try CrossGlassSearch.search([excessive], query: "report", authorizedIDs: [id])
  }
}
