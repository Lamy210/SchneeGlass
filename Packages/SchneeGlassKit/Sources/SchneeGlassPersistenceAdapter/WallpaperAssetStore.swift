import Darwin
import Foundation
import SchneeGlassPOSIXSupport

public enum WallpaperAssetStoreError: Error, Equatable, Sendable {
  case invalidPayload
  case capacityReached
  case unsafeStorage
  case storageFailure
}

/// App-owned immutable wallpaper payloads. Production composition must create
/// exactly one instance under the existing application process lock.
/// Only normalized PNG data from the image adapter may be passed to insert.
/// No source paths, bookmark data, deletion, or configuration mutations.
public actor WallpaperAssetStore {
  public static let maximumAssets = 8
  public static let maximumAssetBytes = 24 * 1024 * 1024

  private static let directory = ["Appearance", "Wallpapers"]
  private static let pngSignature = Data([137, 80, 78, 71, 13, 10, 26, 10])
  private let storage: PhysicalStateStore

  public init(applicationSupportRoot: URL) {
    storage = PhysicalStateStore(rootURL: applicationSupportRoot)
  }

  public func insert(normalizedPNG: Data) throws -> UUID {
    guard Self.isBoundedPNG(normalizedPNG) else {
      throw WallpaperAssetStoreError.invalidPayload
    }
    try Task.checkCancellation()
    let names: [String]
    do {
      names = try storage.regularFileNames(in: Self.directory)
    } catch {
      throw Self.map(error)
    }
    // Count every regular entry, including unknown/orphaned assets. Never
    // delete them or assume unreferenced means owned by this request.
    guard names.count < Self.maximumAssets else {
      throw WallpaperAssetStoreError.capacityReached
    }

    try Task.checkCancellation()
    let id = UUID()
    do {
      try storage.writeAtomically(
        normalizedPNG, in: Self.directory, named: Self.filename(id), replaceExisting: false)
    } catch {
      throw Self.map(error)
    }
    // No post-commit cancellation check: the asset has already been saved.
    return id
  }

  public func load(id: UUID) throws -> Data? {
    try Task.checkCancellation()
    let data: Data?
    do {
      data = try storage.readRegularFile(
        in: Self.directory, named: Self.filename(id), maximumBytes: Self.maximumAssetBytes)
    } catch let error as PhysicalStateStoreError {
      if error == .ioFailure(EFBIG) {
        throw WallpaperAssetStoreError.invalidPayload
      }
      throw Self.map(error)
    } catch {
      throw Self.map(error)
    }
    guard let data else {
      return nil
    }
    guard Self.isBoundedPNG(data) else {
      throw WallpaperAssetStoreError.invalidPayload
    }
    try Task.checkCancellation()
    return data
  }

  private static func isBoundedPNG(_ data: Data) -> Bool {
    data.count > pngSignature.count && data.count <= maximumAssetBytes
      && data.starts(with: pngSignature)
  }

  private static func filename(_ id: UUID) -> String {
    id.uuidString.lowercased() + ".png"
  }

  private static func map(_ error: Error) -> WallpaperAssetStoreError {
    if let physical = error as? PhysicalStateStoreError,
      physical == .unsafeTopology || physical == .invalidPathComponent
    {
      return .unsafeStorage
    }
    return .storageFailure
  }
}
