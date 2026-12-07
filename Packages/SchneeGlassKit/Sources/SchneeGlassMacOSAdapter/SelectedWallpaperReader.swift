import Darwin
import Foundation

public enum SelectedWallpaperReadError: Error, Equatable, Sendable {
  case invalidURL
  case unavailable
  case notRegularFile
  case sizeLimit
  case readFailed
}

/// Reads only a file URL explicitly obtained from a native picker by the caller.
/// No writes, persistent bookmark, network request or arbitrary path API.
public actor SelectedWallpaperReader {
  public init() {}

  public func read(_ url: URL) throws -> Data {
    guard url.isFileURL else {
      throw SelectedWallpaperReadError.invalidURL
    }
    try Task.checkCancellation()
    let scoped = url.startAccessingSecurityScopedResource()
    defer {
      if scoped {
        url.stopAccessingSecurityScopedResource()
      }
    }
    // The picker may already have granted access even when start returns false.
    // The actual read still goes through macOS Sandbox enforcement.
    let descriptor = url.withUnsafeFileSystemRepresentation { path -> Int32 in
      guard let path else {
        return -1
      }
      return Darwin.open(path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC)
    }
    guard descriptor >= 0 else {
      throw SelectedWallpaperReadError.unavailable
    }
    defer { close(descriptor) }

    var metadata = stat()
    guard fstat(descriptor, &metadata) == 0 else {
      throw SelectedWallpaperReadError.readFailed
    }
    guard metadata.st_mode & S_IFMT == S_IFREG else {
      throw SelectedWallpaperReadError.notRegularFile
    }
    let limit = WallpaperImageNormalizer.maximumInputBytes
    guard metadata.st_size > 0, metadata.st_size <= Int64(limit) else {
      throw SelectedWallpaperReadError.sizeLimit
    }
    var result = Data()
    var buffer = [UInt8](repeating: 0, count: 65_536)
    while true {
      try Task.checkCancellation()
      let count = buffer.withUnsafeMutableBytes {
        Darwin.read(descriptor, $0.baseAddress, $0.count)
      }
      if count == 0 {
        break
      }
      if count < 0 && errno == EINTR {
        continue
      }
      guard count > 0 else {
        throw SelectedWallpaperReadError.readFailed
      }
      guard count <= limit - result.count else {
        throw SelectedWallpaperReadError.sizeLimit
      }
      result.append(contentsOf: buffer.prefix(count))
    }
    guard !result.isEmpty else {
      throw SelectedWallpaperReadError.sizeLimit
    }
    // Detect observed size drift, not concurrent same-size content changes.
    var finalMetadata = stat()
    guard fstat(descriptor, &finalMetadata) == 0,
      finalMetadata.st_size == metadata.st_size,
      Int64(result.count) == metadata.st_size
    else {
      throw SelectedWallpaperReadError.readFailed
    }
    try Task.checkCancellation()
    return result
  }
}
