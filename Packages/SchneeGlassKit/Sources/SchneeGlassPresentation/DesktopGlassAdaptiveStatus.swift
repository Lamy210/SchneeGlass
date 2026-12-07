import SchneeGlassDesignSystem
import SwiftUI

/// Preserve the centered natural-size status in roomy panels. A concise
/// alternative may keep critical text visible before the scrolling fallback.
/// The recovery/cancel action always remains outside the scrolling region.
struct DesktopGlassAdaptiveStatus<Message: View, Action: View>: View {
  private let message: Message
  private let compactMessage: Message?
  private let action: Action

  init(
    compactMessage: Message? = nil,
    @ViewBuilder message: () -> Message,
    @ViewBuilder action: () -> Action
  ) {
    self.message = message()
    self.compactMessage = compactMessage
    self.action = action()
  }

  var body: some View {
    if let compactMessage {
      ViewThatFits(in: .vertical) {
        natural(message)
        natural(compactMessage)
        scrolling
      }
    } else {
      ViewThatFits(in: .vertical) {
        natural(message)
        scrolling
      }
    }
  }

  private func natural(_ content: Message) -> some View {
    VStack(spacing: SchneeGlassSpacing.controlGroup) {
      content
      action
    }
    .fixedSize(horizontal: false, vertical: true)
  }

  private var scrolling: some View {
    VStack(spacing: SchneeGlassSpacing.controlGroup) {
      ScrollView {
        message
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity)
      }
      action
        .fixedSize(horizontal: false, vertical: true)
        .layoutPriority(1)
    }
  }
}
