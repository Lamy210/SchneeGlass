import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

public enum WallpaperImageError: Error, Equatable, Sendable {
  case invalidInputSize
  case unsupportedFormat
  case invalidDimensions
  case decodeFailed
  case encodeFailed
  case outputTooLarge
}

/// A bounded, re-encoded still image with no source URL or original metadata.
public struct NormalizedWallpaperImage: Sendable {
  public let pngData: Data
  public let width: Int
  public let height: Int
}

/// Decode in an isolated actor, not on the UI actor. No filesystem or permission
/// operations are performed; the caller must acquire input using a bounded read.
public actor WallpaperImageNormalizer {
  public static let maximumInputBytes = 16 * 1024 * 1024
  public static let maximumOutputBytes = 24 * 1024 * 1024
  public static let maximumSourcePixels = 40_000_000
  public static let maximumSourceDimension = 16_384
  public static let maximumOutputDimension = 2048

  public init() {}

  public func normalize(_ input: Data) throws -> NormalizedWallpaperImage {
    try normalize(input, restoring: false)
  }

  public func restorePNG(_ input: Data) throws -> NormalizedWallpaperImage {
    try normalize(input, restoring: true)
  }

  private func normalize(_ input: Data, restoring: Bool) throws -> NormalizedWallpaperImage {
    try Task.checkCancellation()
    let byteLimit = restoring ? Self.maximumOutputBytes : Self.maximumInputBytes
    guard !input.isEmpty, input.count <= byteLimit else {
      throw WallpaperImageError.invalidInputSize
    }
    let options = [kCGImageSourceShouldCache: false] as CFDictionary
    guard let source = CGImageSourceCreateWithData(input as CFData, options),
      let type = CGImageSourceGetType(source)
    else {
      throw WallpaperImageError.decodeFailed
    }
    let formats =
      restoring ? [UTType.png.identifier] : [UTType.png.identifier, UTType.jpeg.identifier]
    guard formats.contains(type as String),
      CGImageSourceGetCount(source) == 1
    else {
      throw WallpaperImageError.unsupportedFormat
    }
    let dimensionLimit = restoring ? Self.maximumOutputDimension : Self.maximumSourceDimension
    guard
      let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, options) as? [String: Any],
      let width = properties[kCGImagePropertyPixelWidth as String] as? Int,
      let height = properties[kCGImagePropertyPixelHeight as String] as? Int,
      width > 0, height > 0,
      width <= dimensionLimit, height <= dimensionLimit,
      width <= Self.maximumSourcePixels / height
    else {
      throw WallpaperImageError.invalidDimensions
    }

    try Task.checkCancellation()
    let thumbnailOptions: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: Self.maximumOutputDimension,
      kCGImageSourceShouldCacheImmediately: true,
    ]
    guard
      let thumbnail = CGImageSourceCreateThumbnailAtIndex(
        source, 0, thumbnailOptions as CFDictionary),
      CGImageSourceGetStatus(source) == .statusComplete,
      thumbnail.width > 0, thumbnail.height > 0,
      thumbnail.width <= Self.maximumOutputDimension,
      thumbnail.height <= Self.maximumOutputDimension
    else {
      throw WallpaperImageError.decodeFailed
    }

    try Task.checkCancellation()
    let buffer = NSMutableData()
    guard
      let destination = CGImageDestinationCreateWithData(
        buffer as CFMutableData, UTType.png.identifier as CFString, 1, nil)
    else {
      throw WallpaperImageError.encodeFailed
    }
    // The source properties are not forwarded; orientation is applied during
    // thumbnail creation. The encoder may generate its own technical metadata.
    CGImageDestinationAddImage(destination, thumbnail, nil)
    guard CGImageDestinationFinalize(destination) else {
      throw WallpaperImageError.encodeFailed
    }
    guard buffer.length <= Self.maximumOutputBytes else {
      throw WallpaperImageError.outputTooLarge
    }
    try Task.checkCancellation()
    return NormalizedWallpaperImage(
      pngData: buffer as Data, width: thumbnail.width, height: thumbnail.height)
  }
}
