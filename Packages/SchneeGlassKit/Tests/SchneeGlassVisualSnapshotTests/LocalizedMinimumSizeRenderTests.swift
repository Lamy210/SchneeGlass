import AppKit
import FileDomain
import Foundation
import SchneeGlassApplication
import SchneeGlassDomain
import SwiftUI
import Testing

@testable import SchneeGlassPresentation

/// Separate from the committed English pixel baselines. These images are review evidence.
@MainActor
@Suite(.serialized)
struct LocalizedMinimumSizeRenderTests {
  private var outputDirectory: URL? {
    ProcessInfo.processInfo.environment["SCHNEEGLASS_LOCALIZED_RENDER_DIR"].map {
      URL(fileURLWithPath: $0, isDirectory: true)
    }
  }

  @Test
  func workspaceRecoveryAndUnavailable() throws {
    guard let directory = outputDirectory else { return }
    for scheme in [ColorScheme.light, .dark] {
      try render(
        "workspace-recovery", size: CGSize(width: 520, height: 420), scheme: scheme,
        directory: directory
      ) {
        workspace(entries: [], recovery: true)
      }
      try render(
        "workspace-unavailable", size: CGSize(width: 520, height: 420), scheme: scheme,
        directory: directory
      ) {
        workspace(entries: [entry(.unavailable(.volumeUnavailable))], recovery: false)
      }
    }
  }

  @Test
  func desktopUnavailableAndFailed() throws {
    guard let directory = outputDirectory else { return }
    let size = CGSize(width: GlassPlacement.minimumWidth, height: GlassPlacement.minimumHeight)
    for scheme in [ColorScheme.light, .dark] {
      try render("desktop-unavailable", size: size, scheme: scheme, directory: directory) {
        desktop(.unavailable(.volumeUnavailable))
      }
      try render("desktop-failed", size: size, scheme: scheme, directory: directory) {
        desktop(.failed(.enumerationFailed))
      }
    }
  }

  @Test
  func desktopEmptyAndDisabledReconnect() throws {
    guard let directory = outputDirectory else { return }
    let size = CGSize(width: GlassPlacement.minimumWidth, height: GlassPlacement.minimumHeight)
    for scheme in [ColorScheme.light, .dark] {
      try render("desktop-empty", size: size, scheme: scheme, directory: directory) {
        desktop(.empty(emptySnapshot))
      }
      try render("desktop-reconnect-disabled", size: size, scheme: scheme, directory: directory) {
        desktop(.unavailable(.volumeUnavailable), canReconnectSource: false)
      }
    }
  }

  @Test
  func desktopCopying() throws {
    guard let directory = outputDirectory else { return }
    let size = CGSize(width: GlassPlacement.minimumWidth, height: GlassPlacement.minimumHeight)
    for scheme in [ColorScheme.light, .dark] {
      try render("desktop-copy-single", size: size, scheme: scheme, directory: directory) {
        desktop(
          .empty(emptySnapshot),
          interactionState: .copying(
            .init(
              currentIndex: 1, totalCount: 1,
              currentFilename: "日本語の長い名前を持つ資料の確認用合成ファイルです_100%.pdf")))
      }
      try render("desktop-copy-multiple", size: size, scheme: scheme, directory: directory) {
        desktop(
          .empty(emptySnapshot),
          interactionState: .copying(
            .init(currentIndex: 2, totalCount: 4, currentFilename: "資料.pdf")))
      }
    }
  }

  private var emptySnapshot: FolderSnapshot {
    FolderSnapshot(
      folderIdentity: FolderIdentity(
        resourceIdentifier: "localized-render-fixture",
        standardizedURL: URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
          .appendingPathComponent("SchneeGlassLocalizedRenderFixture", isDirectory: true)),
      items: [], isTruncated: false,
      observedAt: Date(timeIntervalSince1970: 1_700_000_000), generation: 1)
  }

  private func entry(
    _ state: GlassContentState, interactionState: InteractionState = .idle
  ) -> GlassWorkspaceEntry {
    GlassWorkspaceEntry(
      id: GlassID(), title: "日本語の長い名前を持つ作業フォルダ", contentState: state,
      interactionState: interactionState)
  }

  private func workspace(entries: [GlassWorkspaceEntry], recovery: Bool) -> some View {
    WorkspaceSurface(
      glasses: entries, isCreatingGlass: false, isRestoring: false,
      isMutatingConfiguration: false, canAddGlass: !recovery,
      requiresConfigurationRecovery: recovery, userMessage: nil,
      onAddGlass: {}, onDismissMessage: {}, onOpen: { _ in }, onReveal: { _ in },
      onRemove: { _ in }, onPlanDrop: { _, _ in false }, onCancelDrop: { _ in },
      onCancelCopy: { _ in }, onPerformDrop: { _, _ in }, canReconnectSource: { _ in true },
      canRefresh: { _ in true })
  }

  private func desktop(
    _ state: GlassContentState, interactionState: InteractionState = .idle,
    canReconnectSource: Bool = true
  ) -> some View {
    DesktopGlassSurface(
      entry: entry(state, interactionState: interactionState), canRemove: true, canRefresh: true,
      canReconnectSource: canReconnectSource,
      onOpen: { _ in }, onReveal: { _ in }, onRemove: {}, onPlanDrop: { _ in false },
      onCancelDrop: {}, onCancelCopy: {}, onPerformDrop: { _ in })
  }

  private func render<Content: View>(
    _ name: String, size: CGSize, scheme: ColorScheme, directory: URL,
    @ViewBuilder content: () -> Content
  ) throws {
    let root = ZStack {
      Color(nsColor: .windowBackgroundColor)
      content()
    }
    .frame(width: size.width, height: size.height)
    .environment(\.locale, Locale(identifier: "ja_JP"))
    .environment(\.colorScheme, scheme)
    .transaction { $0.disablesAnimations = true }
    let host = NSHostingView(rootView: root)
    host.frame = NSRect(origin: .zero, size: size)
    host.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
    host.layoutSubtreeIfNeeded()
    let bitmap = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
    host.cacheDisplay(in: host.bounds, to: bitmap)
    #expect(bitmap.pixelsWide >= Int(size.width))
    #expect(bitmap.pixelsHigh >= Int(size.height))
    let png = try #require(bitmap.representation(using: .png, properties: [:]))
    #expect(!png.isEmpty)
    let appearance = scheme == .dark ? "dark" : "light"
    try png.write(
      to: directory.appendingPathComponent("\(name)-\(appearance).png"),
      options: .withoutOverwriting)
  }
}
