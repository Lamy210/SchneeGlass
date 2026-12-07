import CoreGraphics
import FileDomain
import Foundation
import SchneeGlassDesignSystem
import SwiftUI

// Both file surfaces must address the exact displayed item, never its index
// or name. Keep existing double-click / context-menu behavior while adding
// keyboard and assistive-technology activation.
struct GlassInteractiveFileTile: View {
  @Environment(\.locale) private var locale
  let item: GlassItem
  let onOpen: (GlassItem) -> Void
  let onReveal: (GlassItem) -> Void
  var displayMode: GlassFileDisplayMode = .grid
  var isSelected = false
  var onSelect: (() -> Void)? = nil
  var onPreview: (() -> Void)? = nil
  var thumbnail: CGImage? = nil
  var onThumbnail: (() -> Void)? = nil

  var body: some View {
    let presentation = GlassItemPresentation.make(for: item, locale: locale)
    let metadata =
      displayMode == .list
      ? GlassListItemMetadata.make(for: item, locale: locale) : nil
    tileLabel(presentation, metadata: metadata)
      .background {
        if isSelected {
          RoundedRectangle(cornerRadius: 6).fill(Color.accentColor.opacity(0.18))
        }
      }
      .contentShape(Rectangle())
      .onTapGesture(count: 2) {
        onOpen(item)
      }
      .onTapGesture {
        onSelect?()
      }
      .contextMenu {
        Button(GlassLocalizedText.tileOpen.resolve(locale: locale)) {
          onOpen(item)
        }
        if let onPreview {
          Button(GlassLocalizedText.tileQuickLook.resolve(locale: locale), action: onPreview)
        }
        if let onThumbnail {
          Button(GlassLocalizedText.tileShowThumbnail.resolve(locale: locale), action: onThumbnail)
        }
        Button(GlassLocalizedText.tileReveal.resolve(locale: locale)) {
          onReveal(item)
        }
      }
      .focusable(interactions: .activate)
      .onKeyPress(keys: [.return, .space], phases: [.down, .repeat]) { press in
        if press.key == .space, press.modifiers.isEmpty, let onPreview {
          if press.phase == .down {
            onPreview()
          }
          return .handled
        }
        switch GlassFileTileKeyPolicy.action(
          key: press.key, phase: press.phase, modifiers: press.modifiers
        ) {
        case .open:
          onOpen(item)
          return .handled
        case .consume:
          return .handled
        case .ignore:
          return .ignored
        }
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(presentation.accessibilityLabel)
      .accessibilityValue(metadata?.accessibilityText(locale: locale) ?? "")
      .accessibilityHint(GlassLocalizedText.tileOpenHint.resolve(locale: locale))
      .accessibilityAddTraits(.isButton)
      .accessibilityAddTraits(isSelected ? .isSelected : [])
      .accessibilityAction {
        onOpen(item)
      }
      .accessibilityAction(named: Text(GlassLocalizedText.tileReveal.resolve(locale: locale))) {
        onReveal(item)
      }
  }

  @ViewBuilder
  private func tileLabel(
    _ presentation: GlassItemPresentation, metadata: GlassListItemMetadata?
  ) -> some View {
    switch displayMode {
    case .grid:
      if let thumbnail {
        VStack(spacing: SchneeGlassSpacing.compactContent) {
          Image(decorative: thumbnail, scale: 2)
            .resizable()
            .scaledToFit()
            .frame(height: SchneeGlassMetrics.fileIconHeight)
            .accessibilityHidden(true)
          Text(item.displayName)
            .font(SchneeGlassTypography.supporting)
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
      } else {
        SchneeGlassFileTile(systemImage: presentation.systemImage, title: item.displayName)
      }
    case .list:
      HStack(spacing: SchneeGlassSpacing.controlGroup) {
        if let thumbnail {
          Image(decorative: thumbnail, scale: 2)
            .resizable()
            .scaledToFit()
            .frame(
              width: SchneeGlassMetrics.fileIconHeight, height: SchneeGlassMetrics.fileIconHeight
            )
            .accessibilityHidden(true)
        } else {
          Image(systemName: presentation.systemImage)
            .font(SchneeGlassTypography.largeSymbol)
            .foregroundStyle(.primary)
            .frame(width: SchneeGlassMetrics.fileIconHeight)
            .accessibilityHidden(true)
        }
        VStack(alignment: .leading, spacing: SchneeGlassSpacing.compactContent) {
          Text(item.displayName)
            .font(SchneeGlassTypography.body)
            .lineLimit(2)
            .truncationMode(.middle)
          if let detail = metadata?.displayText {
            Text(detail)
              .font(SchneeGlassTypography.supporting)
              .foregroundStyle(.secondary)
              .lineLimit(2)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .frame(minHeight: SchneeGlassMetrics.minimumControlHitTarget)
      .padding(.vertical, SchneeGlassSpacing.compactContent)
    }
  }
}

enum GlassFileTileKeyPolicy {
  enum Action: Equatable {
    case open
    case consume
    case ignore
  }

  static func action(
    key: KeyEquivalent, phase: KeyPress.Phases, modifiers: EventModifiers
  ) -> Action {
    guard modifiers.isEmpty, key == .return || key == .space else {
      return .ignore
    }
    switch phase {
    case .down: return .open
    case .repeat: return .consume
    default: return .ignore
    }
  }
}
