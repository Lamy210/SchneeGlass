import FileDomain
import Foundation
import SchneeGlassDomain

/// Runtime-only observation correlation. Never serialize or use it to grant access.
fileprivate struct CrossGlassSearchRootBinding: Hashable, Sendable {
  enum Proof: Hashable, Sendable {
    case runtime(RuntimeDirectoryIdentity)
    case legacy(ResourceFingerprint)
  }

  let accessID: UUID
  let proof: Proof
}

/// The Application session owner must construct this from the exact current snapshot
/// successfully read using the associated live handle, not from independent UI values.
public struct CrossGlassSearchSource: Sendable {
  public let glassID: GlassID
  public let snapshot: FolderSnapshot
  fileprivate let rootBinding: CrossGlassSearchRootBinding?

  init(access: FolderAccessHandle, snapshot: FolderSnapshot) {
    self.glassID = access.glassID
    self.snapshot = snapshot
    self.rootBinding = Self.bind(access, to: snapshot.folderIdentity)
  }

  private static func bind(
    _ access: FolderAccessHandle, to folder: FolderIdentity
  ) -> CrossGlassSearchRootBinding? {
    guard access.url.isFileURL, folder.standardizedURL.isFileURL,
      access.url.standardizedFileURL == folder.standardizedURL
    else {
      return nil
    }
    if let runtime = access.runtimeDirectoryIdentity {
      // The native POSIX-backed reader validates the acquired identity before and
      // after enumeration and deliberately omits Foundation's root resource ID.
      guard folder.resourceIdentifier == nil else {
        return nil
      }
      return CrossGlassSearchRootBinding(accessID: access.id, proof: .runtime(runtime))
    }
    // Legacy reads must prove continuity to the acquired fingerprint. Stable
    // observations without an expected root identifier are insufficient here.
    guard let fingerprint = access.fingerprint,
      let identifier = fingerprint.resourceIdentifier, !identifier.isEmpty,
      folder.resourceIdentifier == identifier
    else {
      return nil
    }
    return CrossGlassSearchRootBinding(accessID: access.id, proof: .legacy(fingerprint))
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
  fileprivate let rootBinding: CrossGlassSearchRootBinding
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

/// Pure local snapshot filtering. A caller supplies current session-owned observations,
/// explicit privacy state and authorization. Never opens files or obtains scope.
public enum CrossGlassSearch {
  public static let maximumSources = 64
  public static let maximumItemsPerSource = 500
  public static let maximumResults = 200
  public static let maximumQueryBytes = 256

  public static func search(
    _ sources: [CrossGlassSearchSource], query: String, authorizedIDs: Set<GlassID>,
    privacyMode: Bool
  ) throws -> CrossGlassSearchResult {
    // Fail closed for privacy. Do not return counts or source availability.
    guard !privacyMode else {
      return CrossGlassSearchResult(hits: [], isPartial: false)
    }
    guard query.utf8.count <= maximumQueryBytes else {
      throw CrossGlassSearchError.invalidQuery
    }
    // A total input admission bound; the trusted caller must prefilter authorized sources.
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
      guard let rootBinding = source.rootBinding else {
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
            generation: snapshot.generation, observedAt: snapshot.observedAt,
            rootBinding: rootBinding))
      }
    }
    return CrossGlassSearchResult(hits: hits, isPartial: partial)
  }

  /// Recheck the exact observation in a newly supplied current snapshot. A caller
  /// must implement an explicit authorized live root/item/session recheck before opening.
  /// The existing URL-only open action is not that recheck.
  public static func currentItem(
    for hit: CrossGlassSearchHit, source: CrossGlassSearchSource,
    authorizedIDs: Set<GlassID>, privacyMode: Bool
  ) -> GlassItem? {
    let snapshot = source.snapshot
    guard !privacyMode, authorizedIDs.contains(source.glassID),
      hit.glassID == source.glassID, hit.folderIdentity == snapshot.folderIdentity,
      hit.generation == snapshot.generation, hit.observedAt == snapshot.observedAt,
      snapshot.items.count <= maximumItemsPerSource,
      let rootBinding = source.rootBinding, hit.rootBinding == rootBinding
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

  private static func valid(_ item: GlassItem, in folder: FolderIdentity) -> Bool {
    item.url.isFileURL && item.id.standardizedURL.isFileURL
      && item.id.resourceIdentifier?.isEmpty == false
      && (item.kind == .regular || item.kind == .directory)
      && item.url.standardizedFileURL == item.id.standardizedURL
      && item.url.standardizedFileURL.deletingLastPathComponent() == folder.standardizedURL
  }
}
