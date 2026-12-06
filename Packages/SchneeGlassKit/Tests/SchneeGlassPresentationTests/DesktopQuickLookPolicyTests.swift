import FileDomain
import Foundation
import Testing

@testable import SchneeGlassPresentation

@Test
func quickLookOnlyAllowsRegularCurrentDirectChildren() {
  let root = URL(fileURLWithPath: "/tmp/fixture", isDirectory: true)
  func item(_ name: String, kind: FileKind, resource: String) -> GlassItem {
    let url = root.appendingPathComponent(name)
    return GlassItem(
      id: FileIdentity(resourceIdentifier: resource, standardizedURL: url),
      url: url, displayName: name, kind: kind, isHidden: false)
  }
  let regular = item("document.pdf", kind: .regular, resource: "one")
  let replaced = item("document.pdf", kind: .regular, resource: "two")
  let link = item("link", kind: .symbolicLink, resource: "link")
  let nested = item("sub/child.pdf", kind: .regular, resource: "nested")
  let snapshot = FolderSnapshot(
    folderIdentity: FolderIdentity(resourceIdentifier: nil, standardizedURL: root),
    items: [regular, link, nested], isTruncated: false, generation: 1)
  #expect(DesktopQuickLookPolicy.allows(regular, in: snapshot))
  #expect(!DesktopQuickLookPolicy.allows(replaced, in: snapshot))
  #expect(!DesktopQuickLookPolicy.allows(link, in: snapshot))
  #expect(!DesktopQuickLookPolicy.allows(nested, in: snapshot))
}
