import AppKit
import SwiftUI
import Testing

@testable import SchneeGlassPresentation

@MainActor
@Suite(.serialized)
struct DesktopGlassAdaptiveStatusRenderTests {
  @Test
  func actionMarkerRemainsVisibleWithTallMessage() throws {
    // Pure shape markers isolate layout from localized fonts and native buttons.
    // This exercises the real SwiftUI layout, not a duplicate height formula.
    let compact = try render(height: 72)
    let roomy = try render(height: 300)
    #expect(roomy >= 500)
    #expect(compact >= 500)
  }

  private func render(height: CGFloat) throws -> Int {
    let content = DesktopGlassAdaptiveStatus {
      Rectangle().fill(.blue).frame(width: 80, height: 180)
    } action: {
      Rectangle().fill(.red).frame(width: 32, height: 20)
    }
    .frame(width: 200, height: height)
    .background(.white)
    .clipped()
    let renderer = ImageRenderer(content: content)
    renderer.scale = 1
    let image = try #require(renderer.cgImage)
    let bitmap = NSBitmapImageRep(cgImage: image)
    #expect(bitmap.pixelsWide == 200)
    #expect(bitmap.pixelsHigh == Int(height))
    var actionPixels = 0
    for y in 0..<bitmap.pixelsHigh {
      for x in 0..<bitmap.pixelsWide {
        if let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB),
          color.redComponent > 0.8, color.greenComponent < 0.2, color.blueComponent < 0.2
        {
          actionPixels += 1
        }
      }
    }
    return actionPixels
  }
}
