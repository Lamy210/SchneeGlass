import FileDomain
import Foundation
import SchneeGlassDomain

public struct CrossGlassSearchSource: Sendable {
  public let glassID: GlassID
  public let snapshot: FolderSnapshot

  public init(glassID: GlassID, snapshot: FolderSnapshot) {
    self.glassID = glassID
    self.snapshot = snapshot
  }
}

/// An internal observation, not an access capability. Do not export the embedded identity.
public struct CrossGlassSearchHit: Hashable, Sendable {
  public let glassID: GlassID
  public let folderIdentity: FolderIdentity
  public let itemIdentity: FileIdentity
  public let displayName: String
  public let generation: UInt64
  public let observedAt: Date
}

public struct CrossGlassSearchResult: Sendable {
  public let hits: [CrossGlassSearchHit]
  public let isPartial: Bool
}

public enum CrossGlassSearchError: Error, Equatable, Sendable {
  case invalidQuery
  case tooManySources
  case duplicateSource(GlassID)
  case snapshotLimitExceeded(GlassID)
}

/// Pure, local snapshot filtering. A caller supplies authoritative current snapshots and
/// authorization. This type never opens a file, obtains a scope, or performs a recursive scan.
public enum CrossGlassSearch {
  public static let maximumSources = 64
  public static let maximumItemsPerSource = 500
  public static let maximumResults = 200
  public static let maximumQueryBytes = 256

  public static func search(
    _ sources: [CrossGlassSearchSource], query: String, authorizedIDs: Set<GlassID>,
    privacyMode: Bool = false
  ) throws -> CrossGlassSearchResult {
    // Fail closed for privacy. Do not return counts or source availability.
    guard !privacyMode else {
      return CrossGlassSearchResult(hits: [], isPartial: false)
    }
    guard query.utf8.count <= maximumQueryBytes else {
      throw CrossGlassSearchError.invalidQuery
    }
    guard sources.count <= maximumSources else {
      throw CrossGlassSearchError.tooManySources
    }
    let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !term.isEmpty else {
      return CrossGlassSearchResult(hits: [], isPartial: false)
    }
    var seen: Set<GlassID> = []
    var hits: [CrossGlassSearchHit] = []
    var partial = false
    for source in sources where authorizedIDs.contains(source.glassID) {
      guard seen.insert(source.glassID).inserted else {
        throw CrossGlassSearchError.duplicateSource(source.glassID)
      }
      let snapshot = source.snapshot
      guard snapshot.items.count <= maximumItemsPerSource else {
        throw CrossGlassSearchError.snapshotLimitExceeded(source.glassID)
      }
      partial = partial || snapshot.isTruncated
      guard valid(snapshot.folderIdentity) else {
        partial = true
        continue
      }
      let byPath = Dictionary(grouping: snapshot.items) {
        $0.url.standardizedFileURL.path
      }
      // Preserve caller's source and snapshot order. No filesystem or locale discovery.
      for item in snapshot.items {
        guard !item.isHidden,
          item.displayName.range(
            of: term, options: [.caseInsensitive, .widthInsensitive],
            locale: Locale(identifier: "en_US_POSIX")) != nil
        else {
          continue
        }
        guard let samePath = byPath[item.url.standardizedFileURL.path], samePath.count == 1,
          valid(item, in: snapshot.folderIdentity)
        else {
          partial = true
          continue
        }
        guard hits.count < maximumResults else {
          partial = true
          continue
        }
        hits.append(
          CrossGlassSearchHit(
            glassID: source.glassID, folderIdentity: snapshot.folderIdentity,
            itemIdentity: item.id, displayName: item.displayName,
            generation: snapshot.generation, observedAt: snapshot.observedAt))
      }
    }
    return CrossGlassSearchResult(hits: hits, isPartial: partial)
  }

  /// Recheck the exact observation in a newly supplied current snapshot. A caller
  /// must still use the existing live identity and security-scope checks before opening.
  public static func currentItem(
    for hit: CrossGlassSearchHit, source: CrossGlassSearchSource,
    authorizedIDs: Set<GlassID>, privacyMode: Bool = false
  ) -> GlassItem? {
    let snapshot = source.snapshot
    guard !privacyMode, authorizedIDs.contains(source.glassID),
      hit.glassID == source.glassID, hit.folderIdentity == snapshot.folderIdentity,
      hit.generation == snapshot.generation, hit.observedAt == snapshot.observedAt,
      snapshot.items.count <= maximumItemsPerSource, valid(snapshot.folderIdentity)
    else {
      return nil
    }
    let candidates = snapshot.items.filter {
      $0.url.standardizedFileURL.path == hit.itemIdentity.standardizedURL.path
    }
    guard candidates.count == 1, let item = candidates.first,
      item.id == hit.itemIdentity, item.displayName == hit.displayName,
      !item.isHidden, valid(item, in: snapshot.folderIdentity)
    else {
      return nil
    }
    return item
  }

  private static func valid(_ folder: FolderIdentity) -> Bool {
    folder.standardizedURL.isFileURL && folder.resourceIdentifier?.isEmpty == false
  }

  private static func valid(_ item: GlassItem, in folder: FolderIdentity) -> Bool {
    item.url.isFileURL && item.id.standardizedURL.isFileURL
      && item.id.resourceIdentifier?.isEmpty == false
      && (item.kind == .regular || item.kind == .directory)
      && item.url.standardizedFileURL == item.id.standardizedURL
      && item.url.standardizedFileURL.deletingLastPathComponent() == folder.standardizedURL
  }
}
