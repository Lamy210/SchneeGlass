import SchneeGlassDesignSystem
import SwiftUI

/// Preserve the centered natural-size status in roomy panels. In a short panel,
/// only the explanation scrolls; the existing recovery/cancel action stays outside it.
struct DesktopGlassAdaptiveStatus<Message: View, Action: View>: View {
  private let message: Message
  private let action: Action

  init(@ViewBuilder message: () -> Message, @ViewBuilder action: () -> Action) {
    self.message = message()
    self.action = action()
  }

  var body: some View {
    ViewThatFits(in: .vertical) {
      VStack(spacing: SchneeGlassSpacing.controlGroup) {
        message
        action
      }
      .fixedSize(horizontal: false, vertical: true)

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
}
