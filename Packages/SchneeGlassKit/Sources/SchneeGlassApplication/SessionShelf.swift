import FileDomain
import Foundation
import SchneeGlassDomain

public enum SessionShelfError: Error, Equatable, Sendable {
  case unavailableItem
  case capacityReached
}

/// A session-only reference. It confers no permission to read or open a file.
/// Never persist or serialize it as an external capability.
public struct SessionShelfReference: Hashable, Sendable {
  public let glassID: GlassID
  public let folderIdentity: FolderIdentity
  public let itemIdentity: FileIdentity
}

/// Pure bounded membership model. A caller supplies the current authoritative
/// folder snapshot; this model performs no I/O, discovery or authorization.
public struct SessionShelf: Sendable {
  public static let maximumReferences = 32
  public private(set) var references: [SessionShelfReference] = []

  public init() {}

  public mutating func pin(
    glassID: GlassID, itemID: FileIdentity, snapshot: FolderSnapshot
  ) throws {
    guard let folderResource = snapshot.folderIdentity.resourceIdentifier, !folderResource.isEmpty,
      let itemResource = itemID.resourceIdentifier, !itemResource.isEmpty,
      snapshot.folderIdentity.standardizedURL.isFileURL, itemID.standardizedURL.isFileURL,
      Self.match(itemID, in: snapshot) != nil
    else {
      throw SessionShelfError.unavailableItem
    }
    let reference = SessionShelfReference(
      glassID: glassID, folderIdentity: snapshot.folderIdentity, itemIdentity: itemID)
    guard !references.contains(reference) else {
      return
    }
    guard references.count < Self.maximumReferences else {
      throw SessionShelfError.capacityReached
    }
    references.append(reference)
  }

  /// Dropping a virtual reference does not touch the referenced source.
  public mutating func unpin(_ reference: SessionShelfReference) {
    references.removeAll { $0 == reference }
  }

  public mutating func clear() {
    references.removeAll()
  }

  /// Returns only a match in the supplied current snapshot. A future caller
  /// must separately revalidate live identity and access before any action.
  public func currentItem(
    for reference: SessionShelfReference, glassID: GlassID, snapshot: FolderSnapshot
  ) -> GlassItem? {
    guard references.contains(reference), reference.glassID == glassID,
      reference.folderIdentity == snapshot.folderIdentity
    else {
      return nil
    }
    return Self.match(reference.itemIdentity, in: snapshot)
  }

  private static func match(_ id: FileIdentity, in snapshot: FolderSnapshot) -> GlassItem? {
    let candidates = snapshot.items.filter {
      $0.url.isFileURL && $0.url.standardizedFileURL.path == id.standardizedURL.path
    }
    guard candidates.count == 1, let item = candidates.first, item.id == id,
      item.kind == .regular || item.kind == .directory,
      item.url.isFileURL, item.url.standardizedFileURL == id.standardizedURL,
      item.url.standardizedFileURL.deletingLastPathComponent()
        == snapshot.folderIdentity.standardizedURL
    else {
      return nil
    }
    return item
  }
}
