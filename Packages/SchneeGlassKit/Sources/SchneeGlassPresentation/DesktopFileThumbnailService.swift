import CoreGraphics
import Foundation
import QuickLookThumbnailing

/// Explicit, bounded native thumbnail generation. No disk cache, new scope,
/// arbitrary path endpoint, or automatic requests for all snapshot items.
@MainActor
final class DesktopFileThumbnailService {
  static let shared = DesktopFileThumbnailService()
  static let maximumPixelDimension = 128
  private var isGenerating = false

  private init() {}

  func generate(url: URL) async -> CGImage? {
    guard url.isFileURL, !isGenerating, !Task.isCancelled else {
      return nil
    }
    isGenerating = true
    defer { isGenerating = false }
    let request = QLThumbnailGenerator.Request(
      fileAt: url, size: CGSize(width: 64, height: 64), scale: 2,
      representationTypes: .thumbnail)
    let image: CGImage? = await withCheckedContinuation { continuation in
      QLThumbnailGenerator.shared.generateBestRepresentation(for: request) {
        representation, error in
        continuation.resume(returning: error == nil ? representation?.cgImage : nil)
      }
    }
    guard !Task.isCancelled, let image,
      image.width > 0, image.height > 0,
      image.width <= Self.maximumPixelDimension, image.height <= Self.maximumPixelDimension
    else {
      return nil
    }
    return image
  }
}
