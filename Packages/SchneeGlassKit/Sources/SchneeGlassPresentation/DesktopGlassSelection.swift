import FileDomain

/// View-local selection. The displayed order determines range selection but
/// stable identities, never row indices or display names, determine membership.
struct DesktopGlassSelection: Equatable {
  private(set) var selected: Set<FileIdentity> = []
  private(set) var anchor: FileIdentity?

  mutating func retain(_ visible: [FileIdentity]) {
    let ids = Set(visible)
    selected.formIntersection(ids)
    if let anchor, !ids.contains(anchor) {
      self.anchor = nil
    }
  }

  mutating func select(
    _ id: FileIdentity, visible: [FileIdentity], extending: Bool, toggling: Bool
  ) {
    retain(visible)
    guard let targetIndex = visible.firstIndex(of: id) else {
      return
    }
    if extending, let anchor, let anchorIndex = visible.firstIndex(of: anchor) {
      let range = min(anchorIndex, targetIndex)...max(anchorIndex, targetIndex)
      let rangeIDs = Set(visible[range])
      selected = toggling ? selected.union(rangeIDs) : rangeIDs
    } else if toggling {
      if !selected.insert(id).inserted {
        selected.remove(id)
      }
      anchor = id
    } else {
      selected = [id]
      anchor = id
    }
  }

  mutating func clear() {
    selected.removeAll()
    anchor = nil
  }
}
