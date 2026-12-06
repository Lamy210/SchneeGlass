import FileDomain
import Foundation
import Testing

@testable import SchneeGlassPresentation

private func selectionIdentity(_ name: String, resource: String? = nil) -> FileIdentity {
  FileIdentity(
    resourceIdentifier: resource,
    standardizedURL: URL(fileURLWithPath: "/tmp/fixture/\(name)"))
}

@Test
func desktopSelectionSupportsSingleToggleAndRange() {
  let a = selectionIdentity("a")
  let b = selectionIdentity("b")
  let c = selectionIdentity("c")
  let d = selectionIdentity("d")
  let visible = [a, b, c, d]
  var selection = DesktopGlassSelection()
  selection.select(b, visible: visible, extending: false, toggling: false)
  #expect(selection.selected == [b])
  selection.select(d, visible: visible, extending: true, toggling: false)
  #expect(selection.selected == [b, c, d])
  selection.select(c, visible: visible, extending: false, toggling: true)
  #expect(selection.selected == [b, d])
  selection.select(a, visible: visible, extending: true, toggling: true)
  #expect(selection.selected == [a, b, c, d])
  selection.clear()
  #expect(selection.selected.isEmpty)
  #expect(selection.anchor == nil)
}

@Test
func desktopSelectionPrunesFilteredAndReplacedItems() {
  let original = selectionIdentity("same", resource: "old")
  let replacement = selectionIdentity("same", resource: "new")
  let other = selectionIdentity("other")
  var selection = DesktopGlassSelection()
  selection.select(original, visible: [original, other], extending: false, toggling: false)
  selection.retain([replacement, other])
  #expect(selection.selected.isEmpty)
  #expect(selection.anchor == nil)
  selection.select(original, visible: [replacement, other], extending: false, toggling: false)
  #expect(selection.selected.isEmpty)
}

@Test
func desktopSelectionRangeUsesCurrentDisplayedOrder() {
  let a = selectionIdentity("a")
  let b = selectionIdentity("b")
  let c = selectionIdentity("c")
  var selection = DesktopGlassSelection()
  selection.select(a, visible: [a, b, c], extending: false, toggling: false)
  selection.select(b, visible: [a, c, b], extending: true, toggling: false)
  #expect(selection.selected == [a, b, c])
  selection.retain([c, b])
  #expect(selection.selected == [b, c])
  #expect(selection.anchor == nil)
}
