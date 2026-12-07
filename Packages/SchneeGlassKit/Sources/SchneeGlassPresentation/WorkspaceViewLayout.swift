import SchneeGlassDomain

enum WorkspaceViewLayoutMode: Hashable {
  case list
  case tabs
  case split
}

struct WorkspaceViewLayout: Equatable {
  let mode: WorkspaceViewLayoutMode
  let primary: GlassID?
  let secondary: GlassID?

  static func resolve(
    mode: WorkspaceViewLayoutMode, ids: [GlassID],
    primary: GlassID?, secondary: GlassID?, requiresList: Bool
  ) -> Self {
    var seen: Set<GlassID> = []
    let uniqueIDs = ids.filter { seen.insert($0).inserted }
    guard !requiresList, mode != .list, uniqueIDs.count >= 2 else {
      return Self(mode: .list, primary: nil, secondary: nil)
    }
    let first = primary.flatMap { uniqueIDs.contains($0) ? $0 : nil } ?? uniqueIDs.first
    guard mode == .split else {
      return Self(mode: .tabs, primary: first, secondary: nil)
    }
    let preferred = secondary.flatMap { ids.contains($0) && $0 != first ? $0 : nil }
    let second = preferred ?? ids.first { $0 != first }
    return Self(mode: second == nil ? .tabs : .split, primary: first, secondary: second)
  }
}
