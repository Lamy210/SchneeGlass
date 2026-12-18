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

private func searchAccess(_ id: GlassID, root: FolderIdentity) -> FolderAccessHandle {
  FolderAccessHandle(
    glassID: id, url: root.standardizedURL,
    fingerprint: ResourceFingerprint(
      volumeIdentifier: "fixture-volume", resourceIdentifier: root.resourceIdentifier))
}

private func searchSource(
  _ access: FolderAccessHandle, root: FolderIdentity, items: [GlassItem],
  truncated: Bool = false, generation: UInt64 = 1,
  observedAt: Date = Date(timeIntervalSince1970: 1)
) -> CrossGlassSearchSource {
  CrossGlassSearchSource(
    access: access,
    snapshot: FolderSnapshot(
      folderIdentity: root, items: items, isTruncated: truncated,
      observedAt: observedAt, generation: generation))
}

@Test
func crossGlassSearchUsesOnlyAuthorizedSnapshotsAndReportsPartial() throws {
  let a = GlassID()
  let b = GlassID()
  let rootA = searchRoot("fixture-a")
  let rootB = searchRoot("fixture-b")
  let first = searchSource(
    searchAccess(a, root: rootA), root: rootA,
    items: [searchItem("Report.txt", in: rootA), searchItem("other.txt", in: rootA)],
    truncated: true)
  let second = searchSource(
    searchAccess(b, root: rootB), root: rootB,
    items: [
      searchItem("report.md", in: rootB),
      searchItem("report-hidden", in: rootB, hidden: true),
    ])
  let all = try CrossGlassSearch.search(
    [first, second], query: "report", authorizedIDs: [a, b], privacyMode: false)
  #expect(all.hits.map(\.displayName) == ["Report.txt", "report.md"])
  #expect(all.isPartial)
  let limited = try CrossGlassSearch.search(
    [first, second], query: "report", authorizedIDs: [b], privacyMode: false)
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
  let access = searchAccess(id, root: root)
  let source = searchSource(access, root: root, items: [item])
  let result = try CrossGlassSearch.search(
    [source], query: "report", authorizedIDs: [id], privacyMode: false)
  let hit = try #require(result.hits.first)
  #expect(
    CrossGlassSearch.currentItem(
      for: hit, source: source, authorizedIDs: [id], privacyMode: false) == item)
  #expect(
    CrossGlassSearch.currentItem(
      for: hit, source: source, authorizedIDs: [], privacyMode: false) == nil)
  let replacement = searchSource(
    access, root: root, items: [searchItem("report.txt", in: root, resource: "replacement")])
  #expect(
    CrossGlassSearch.currentItem(
      for: hit, source: replacement, authorizedIDs: [id], privacyMode: false) == nil)
  let later = searchSource(access, root: root, items: [item], generation: 2)
  #expect(
    CrossGlassSearch.currentItem(
      for: hit, source: later, authorizedIDs: [id], privacyMode: false) == nil)
  #expect(
    CrossGlassSearch.currentItem(
      for: hit, source: source, authorizedIDs: [id], privacyMode: true) == nil)
}

@Test
func crossGlassSearchRejectsAmbiguousPathsAndEnforcesBounds() throws {
  let id = GlassID()
  let root = searchRoot("fixture-limits")
  let item = searchItem("report.txt", in: root)
  let access = searchAccess(id, root: root)
  let ambiguous = searchSource(
    access, root: root, items: [item, searchItem("report.txt", in: root, resource: "duplicate")])
  let rejected = try CrossGlassSearch.search(
    [ambiguous], query: "report", authorizedIDs: [id], privacyMode: false)
  #expect(rejected.hits.isEmpty)
  #expect(rejected.isPartial)
  let items = (0...CrossGlassSearch.maximumResults).map {
    searchItem("report-\($0).txt", in: root, resource: String($0))
  }
  let source = searchSource(access, root: root, items: items)
  let capped = try CrossGlassSearch.search(
    [source], query: "report", authorizedIDs: [id], privacyMode: false)
  #expect(capped.hits.count == CrossGlassSearch.maximumResults)
  #expect(capped.isPartial)
  #expect(throws: CrossGlassSearchError.duplicateSource(id)) {
    try CrossGlassSearch.search(
      [source, source], query: "report", authorizedIDs: [id], privacyMode: false)
  }
  #expect(throws: CrossGlassSearchError.invalidQuery) {
    try CrossGlassSearch.search(
      [source], query: String(repeating: "a", count: 257), authorizedIDs: [id], privacyMode: false)
  }
  let excessive = searchSource(
    access, root: root, items: Array(repeating: item, count: 501))
  #expect(throws: CrossGlassSearchError.snapshotLimitExceeded(id)) {
    try CrossGlassSearch.search(
      [excessive], query: "report", authorizedIDs: [id], privacyMode: false)
  }
}

@Test
func crossGlassSearchBindsRuntimeSnapshotToAcquiredFolder() throws {
  let id = GlassID()
  let path = searchRoot("runtime-root").standardizedURL
  let root = FolderIdentity(resourceIdentifier: nil, standardizedURL: path)
  let runtime = RuntimeDirectoryIdentity(deviceIdentifier: 1, objectIdentifier: 2)
  let handle = FolderAccessHandle(glassID: id, url: path, runtimeDirectoryIdentity: runtime)
  let item = searchItem("report.txt", in: root)
  let source = searchSource(handle, root: root, items: [item])
  let result = try CrossGlassSearch.search(
    [source], query: "report", authorizedIDs: [id], privacyMode: false)
  #expect(!result.isPartial)
  let hit = try #require(result.hits.first)
  #expect(
    CrossGlassSearch.currentItem(
      for: hit, source: source, authorizedIDs: [id], privacyMode: false) == item)
  let reopened = FolderAccessHandle(glassID: id, url: path, runtimeDirectoryIdentity: runtime)
  let replaced = FolderAccessHandle(
    id: handle.id, glassID: id, url: path,
    runtimeDirectoryIdentity: RuntimeDirectoryIdentity(deviceIdentifier: 1, objectIdentifier: 3))
  let wrongGlass = FolderAccessHandle(
    id: handle.id, glassID: GlassID(), url: path, runtimeDirectoryIdentity: runtime)
  let wrongRoot = FolderAccessHandle(
    id: handle.id, glassID: id, url: searchRoot("other-root").standardizedURL,
    runtimeDirectoryIdentity: runtime)
  for access in [reopened, replaced, wrongGlass, wrongRoot] {
    let candidate = searchSource(access, root: root, items: [item])
    #expect(
      CrossGlassSearch.currentItem(
        for: hit, source: candidate, authorizedIDs: [id], privacyMode: false) == nil)
  }
  let later = searchSource(
    handle, root: root, items: [item], observedAt: Date(timeIntervalSince1970: 2))
  #expect(
    CrossGlassSearch.currentItem(
      for: hit, source: later, authorizedIDs: [id], privacyMode: false) == nil)
}

@Test
func crossGlassSearchRejectsUnprovenOrMismatchedRootBinding() throws {
  let id = GlassID()
  let root = searchRoot("legacy-root")
  let item = searchItem("report.txt", in: root)
  let nilRoot = FolderIdentity(resourceIdentifier: nil, standardizedURL: root.standardizedURL)
  let missing = FolderAccessHandle(glassID: id, url: root.standardizedURL)
  let mismatch = FolderAccessHandle(
    glassID: id, url: root.standardizedURL,
    fingerprint: ResourceFingerprint(
      volumeIdentifier: "fixture-volume", resourceIdentifier: "bad"))
  let runtime = FolderAccessHandle(
    glassID: id, url: root.standardizedURL,
    runtimeDirectoryIdentity: RuntimeDirectoryIdentity(deviceIdentifier: 1, objectIdentifier: 2))
  let wrongPath = FolderAccessHandle(
    glassID: id, url: searchRoot("wrong-root").standardizedURL,
    fingerprint: ResourceFingerprint(
      volumeIdentifier: "fixture-volume", resourceIdentifier: root.resourceIdentifier))
  let cases = [
    searchSource(missing, root: nilRoot, items: [item]),
    searchSource(missing, root: root, items: [item]),
    searchSource(mismatch, root: root, items: [item]),
    searchSource(runtime, root: root, items: [item]),
    searchSource(wrongPath, root: root, items: [item]),
  ]
  for source in cases {
    let result = try CrossGlassSearch.search(
      [source], query: "report", authorizedIDs: [id], privacyMode: false)
    #expect(result.hits.isEmpty)
    #expect(result.isPartial)
  }
  let unauthorized = try CrossGlassSearch.search(
    cases, query: "report", authorizedIDs: [], privacyMode: false)
  #expect(unauthorized.hits.isEmpty)
  #expect(!unauthorized.isPartial)
}
