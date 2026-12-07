import FileDomain
import SchneeGlassDesignSystem
import SwiftUI

struct WorkspaceProjectHintsView: View {
  @Environment(\.locale) private var locale
  let snapshot: FolderSnapshot

  var body: some View {
    let hints = WorkspaceProjectHint.detect(in: snapshot)
    VStack(alignment: .leading, spacing: SchneeGlassSpacing.compactContent) {
      Label(
        GlassLocalizedText.projectHintsTitle.resolve(locale: locale),
        systemImage: "chevron.left.forwardslash.chevron.right"
      )
      .font(SchneeGlassTypography.body)
      if hints.isEmpty {
        Text(GlassLocalizedText.projectHintsNone.resolve(locale: locale))
          .font(SchneeGlassTypography.supporting)
      } else {
        ForEach(hints, id: \.self) { hint in
          Text(verbatim: hint.rawValue)
            .font(SchneeGlassTypography.supporting)
        }
      }
      Text(GlassLocalizedText.projectHintsScope.resolve(locale: locale))
        .font(SchneeGlassTypography.supporting)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
      if snapshot.isTruncated {
        Text(GlassLocalizedText.projectHintsTruncated.resolve(locale: locale))
          .font(SchneeGlassTypography.supporting)
          .foregroundStyle(.secondary)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .contain)
  }
}
