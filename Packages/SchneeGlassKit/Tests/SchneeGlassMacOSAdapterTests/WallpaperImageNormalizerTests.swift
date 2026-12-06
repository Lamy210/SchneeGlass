import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers

@testable import SchneeGlassMacOSAdapter

private func wallpaperFixture(width: Int, height: Int, type: UTType = .png) throws -> Data {
  let context = try #require(
    CGContext(
      data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
  context.setFillColor(red: 0.3, green: 0.5, blue: 0.7, alpha: 1)
  context.fill(CGRect(x: 0, y: 0, width: width, height: height))
  let image = try #require(context.makeImage())
  let buffer = NSMutableData()
  let encoder = try #require(
    CGImageDestinationCreateWithData(
      buffer as CFMutableData, type.identifier as CFString, 1, nil))
  CGImageDestinationAddImage(encoder, image, nil)
  #expect(CGImageDestinationFinalize(encoder))
  return buffer as Data
}

@Test
func wallpaperNormalizerDownsamplesAndProducesPNG() async throws {
  let input = try wallpaperFixture(width: 3000, height: 1500)
  let result = try await WallpaperImageNormalizer().normalize(input)
  #expect(result.width == 2048)
  #expect(result.height == 1024)
  #expect(result.pngData.count <= WallpaperImageNormalizer.maximumOutputBytes)
  let source = try #require(CGImageSourceCreateWithData(result.pngData as CFData, nil))
  #expect(CGImageSourceGetType(source) as String? == UTType.png.identifier)
}

@Test
func wallpaperNormalizerAcceptsJPEGAndRejectsUnsupportedImage() async throws {
  let normalizer = WallpaperImageNormalizer()
  let jpeg = try wallpaperFixture(width: 64, height: 32, type: .jpeg)
  let result = try await normalizer.normalize(jpeg)
  #expect(result.width == 64)
  #expect(result.height == 32)
  let gif = try wallpaperFixture(width: 32, height: 32, type: .gif)
  await #expect(throws: WallpaperImageError.unsupportedFormat) {
    try await normalizer.normalize(gif)
  }
}

@Test
func wallpaperNormalizerRejectsInvalidAndOversizedBytes() async {
  let normalizer = WallpaperImageNormalizer()
  await #expect(throws: WallpaperImageError.invalidInputSize) {
    try await normalizer.normalize(Data())
  }
  await #expect(throws: WallpaperImageError.invalidInputSize) {
    try await normalizer.normalize(
      Data(count: WallpaperImageNormalizer.maximumInputBytes + 1))
  }
  await #expect(throws: WallpaperImageError.decodeFailed) {
    try await normalizer.normalize(Data("not an image".utf8))
  }
}

@Test
func wallpaperRestoreAcceptsNormalizedPNGAndRejectsOtherOrOversizedImages() async throws {
  let normalizer = WallpaperImageNormalizer()
  let source = try wallpaperFixture(width: 64, height: 32, type: .jpeg)
  let normalized = try await normalizer.normalize(source)
  let restored = try await normalizer.restorePNG(normalized.pngData)
  #expect(restored.width == 64)
  #expect(restored.height == 32)
  await #expect(throws: WallpaperImageError.unsupportedFormat) {
    try await normalizer.restorePNG(source)
  }
  let oversized = try wallpaperFixture(width: 2049, height: 1)
  await #expect(throws: WallpaperImageError.invalidDimensions) {
    try await normalizer.restorePNG(oversized)
  }
}
