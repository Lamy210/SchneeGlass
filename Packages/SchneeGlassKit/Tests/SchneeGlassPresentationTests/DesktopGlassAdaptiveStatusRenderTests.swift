import AppKit
import SwiftUI
import Testing

@testable import SchneeGlassPresentation

@MainActor
@Suite(.serialized)
struct DesktopGlassAdaptiveStatusRenderTests {
  @Test
  func actionMarkerRemainsVisibleWithTallMessage() throws {
    // Validate the renderer and color classifier independently before testing layout.
    let marker = Rectangle().fill(Color(red: 1, green: 0, blue: 0)).frame(width: 32, height: 20)
    let control = try redPixels(height: 72) { marker }
    try #require(control >= 500)
    let negative = try redPixels(height: 72) { Color.white }
    #expect(negative == 0)

    let roomy = try renderStatus(height: 300)
    let compact = try renderStatus(height: 72)
    #expect(roomy >= 500)
    #expect(compact >= 500)
  }

  @Test
  func compactMessageIsUsedOnlyWhenNaturalMessageDoesNotFit() throws {
    let marker = Rectangle().fill(Color(red: 1, green: 0, blue: 0)).frame(width: 32, height: 20)
    // Use the same calibrated sRGB marker as the action visibility test.
    try #require(try redPixels(height: 100) { marker } >= 500)

    func render(height: CGFloat) throws -> Int {
      try redPixels(height: height) {
        DesktopGlassAdaptiveStatus(
          compactMessage: marker
        ) {
          Rectangle().fill(Color.blue).frame(width: 80, height: 180)
        } action: {
          Rectangle().fill(Color.green).frame(width: 32, height: 20)
        }
      }
    }
    #expect(try render(height: 300) == 0)
    #expect(try render(height: 100) >= 500)
  }

  private func renderStatus(height: CGFloat) throws -> Int {
    try redPixels(height: height) {
      DesktopGlassAdaptiveStatus {
        Rectangle().fill(Color(red: 0, green: 0, blue: 1)).frame(width: 80, height: 180)
      } action: {
        Rectangle().fill(Color(red: 1, green: 0, blue: 0)).frame(width: 32, height: 20)
      }
    }
  }

  private func redPixels<Content: View>(height: CGFloat, @ViewBuilder content: () -> Content) throws
    -> Int
  {
    let root = content()
      .frame(width: 200, height: height)
      .background(Color.white)
      .clipped()
    let host = NSHostingView(rootView: root)
    host.frame = NSRect(x: 0, y: 0, width: 200, height: height)
    host.appearance = NSAppearance(named: .aqua)
    host.layoutSubtreeIfNeeded()
    let bitmap = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
    host.cacheDisplay(in: host.bounds, to: bitmap)
    try #require(bitmap.pixelsWide == 200)
    try #require(bitmap.pixelsHigh == Int(height))
    var count = 0
    for y in 0..<bitmap.pixelsHigh {
      for x in 0..<bitmap.pixelsWide {
        if let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB),
          color.redComponent > 0.8, color.greenComponent < 0.2, color.blueComponent < 0.2
        {
          count += 1
        }
      }
    }
    return count
  }
}
