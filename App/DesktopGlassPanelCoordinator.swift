import AppKit
import SchneeGlassApplication
import SchneeGlassDomain
import SchneeGlassMacOSAdapter
import SchneeGlassPersistenceAdapter
import SchneeGlassPresentation
import SwiftUI
import UniformTypeIdentifiers

private struct DesktopGlassWindowControls: View {
  @Environment(\.locale) private var locale
  let isPositionLocked: Bool
  let keepsOnTop: Bool
  let showsOnAllSpaces: Bool
  let opacityPreset: DesktopGlassOpacityPreset
  let backgroundMaterial: GlassBackgroundMaterial
  let usesCompactFileTiles: Bool
  let fileSortPreference: DesktopGlassFileSortPreference
  let putsFoldersFirst: Bool
  let showsReconnect: Bool
  let canReconnect: Bool
  let canRevealConnectedFolder: Bool
  let canRename: Bool
  let canChangeSpacesBehavior: Bool
  let canSnap: Bool
  let onTogglePositionLock: @MainActor () -> Void
  let onToggleKeepOnTop: @MainActor () -> Void
  let onToggleSpacesBehavior: @MainActor () -> Void
  let onSetOpacity: @MainActor (DesktopGlassOpacityPreset) -> Void
  let onSetMaterial: @MainActor (GlassBackgroundMaterial) -> Void
  let onEditAppearance: @MainActor () -> Void
  let hasSessionWallpaper: Bool
  let wallpaperScaling: GlassWallpaperScaling
  let onSetWallpaperScaling: @MainActor (GlassWallpaperScaling) -> Void
  let onChooseWallpaper: @MainActor () -> Void
  let onClearWallpaper: @MainActor () -> Void
  let onToggleCompactFileTiles: @MainActor () -> Void
  let onSetFileSort: @MainActor (DesktopGlassFileSortPreference) -> Void
  let onToggleFoldersFirst: @MainActor () -> Void
  let onReconnect: @MainActor () -> Void
  let onRevealConnectedFolder: @MainActor () -> Void
  let onLaunchFolder: @MainActor (FolderLaunchDestination) -> Void
  let onRename: @MainActor () -> Void
  let onSnap: @MainActor (DesktopGlassSnapPreset) -> Void

  private func text(_ key: SchneeGlassPanelText) -> String {
    key.resolve(locale: locale)
  }

  private func materialText(_ material: GlassBackgroundMaterial) -> SchneeGlassPanelText {
    switch material {
    case .regular: .materialRegular
    case .thin: .materialThin
    case .thick: .materialThick
    case .solid: .materialSolid
    case .auroraGradient: .materialAurora
    case .midnightGradient: .materialMidnight
    case .roseGradient: .materialRose
    }
  }

  var body: some View {
    HStack(spacing: 6) {
      Button(action: onTogglePositionLock) {
        Image(systemName: isPositionLocked ? "lock.fill" : "lock.open")
          .frame(width: 20, height: 20)
      }
      .help(text(isPositionLocked ? .unlockPosition : .lockPosition))
      .accessibilityLabel(text(isPositionLocked ? .unlockPosition : .lockPosition))

      Menu {
        Button(action: onRename) {
          Label(text(.renameMenu), systemImage: "pencil")
        }
        .disabled(!canRename)

        if canRevealConnectedFolder {
          Button(action: onRevealConnectedFolder) {
            Label(text(.revealFolder), systemImage: "folder")
          }
          Button {
            onLaunchFolder(.terminal)
          } label: {
            Label(text(.openTerminal), systemImage: "terminal")
          }
          Button {
            onLaunchFolder(.visualStudioCode)
          } label: {
            Label(text(.openVSCode), systemImage: "chevron.left.forwardslash.chevron.right")
          }
        }

        Divider()

        Button(action: onToggleKeepOnTop) {
          Label(
            text(keepsOnTop ? .stopKeepOnTop : .keepOnTop),
            systemImage: keepsOnTop ? "checkmark.circle.fill" : "circle"
          )
        }

        Button(action: onToggleSpacesBehavior) {
          Label(
            text(showsOnAllSpaces ? .stopAllSpaces : .showAllSpaces),
            systemImage: showsOnAllSpaces ? "checkmark.circle.fill" : "circle"
          )
        }
        .disabled(!canChangeSpacesBehavior)

        Menu {
          Button {
            onSetOpacity(.full)
          } label: {
            Label(
              "100%",
              systemImage: opacityPreset == .full ? "checkmark" : "circle"
            )
          }
          Button {
            onSetOpacity(.ninety)
          } label: {
            Label(
              "90%",
              systemImage: opacityPreset == .ninety ? "checkmark" : "circle"
            )
          }
          Button {
            onSetOpacity(.eighty)
          } label: {
            Label(
              "80%",
              systemImage: opacityPreset == .eighty ? "checkmark" : "circle"
            )
          }
          Button {
            onSetOpacity(.seventy)
          } label: {
            Label(
              "70%",
              systemImage: opacityPreset == .seventy ? "checkmark" : "circle"
            )
          }
        } label: {
          Label(
            SchneeGlassPanelText.opacity(percentage: opacityPreset.percentageLabel, locale: locale),
            systemImage: "circle.lefthalf.filled"
          )
        }

        Menu {
          ForEach(GlassBackgroundMaterial.allCases, id: \.self) { material in
            Button {
              onSetMaterial(material)
            } label: {
              Label(
                text(materialText(material)),
                systemImage: backgroundMaterial == material ? "checkmark" : "circle"
              )
            }
          }
        } label: {
          Label(text(.backgroundMaterial), systemImage: "square.on.square")
        }

        Button(action: onEditAppearance) {
          Label(text(.appearanceStudio), systemImage: "paintpalette")
        }
        Button(action: onChooseWallpaper) {
          Label(text(.chooseSessionWallpaper), systemImage: "photo")
        }
        if hasSessionWallpaper {
          Menu(text(.wallpaperScaling)) {
            ForEach(GlassWallpaperScaling.allCases, id: \.self) { scaling in
              Button {
                onSetWallpaperScaling(scaling)
              } label: {
                Label(
                  text(scaling == .fit ? .wallpaperFit : .wallpaperFill),
                  systemImage: wallpaperScaling == scaling ? "checkmark" : "circle")
              }
            }
          }
          Button(action: onClearWallpaper) {
            Label(text(.clearSessionWallpaper), systemImage: "photo.badge.minus")
          }
        }

        Button(action: onToggleCompactFileTiles) {
          Label(
            text(.compactTiles),
            systemImage: usesCompactFileTiles ? "checkmark.circle.fill" : "circle"
          )
        }
        .accessibilityLabel(text(usesCompactFileTiles ? .disableCompactTiles : .enableCompactTiles))

        Menu {
          Button {
            onSetFileSort(.nameAscending)
          } label: {
            Label(
              text(.sortName),
              systemImage: fileSortPreference == .nameAscending ? "checkmark" : "circle"
            )
          }
          Button {
            onSetFileSort(.modifiedNewest)
          } label: {
            Label(
              text(.sortModified),
              systemImage: fileSortPreference == .modifiedNewest ? "checkmark" : "circle"
            )
          }
          Button {
            onSetFileSort(.sizeLargest)
          } label: {
            Label(
              text(.sortSize),
              systemImage: fileSortPreference == .sizeLargest ? "checkmark" : "circle"
            )
          }
        } label: {
          Label(text(.sortFiles), systemImage: "arrow.up.arrow.down")
        }

        Button(action: onToggleFoldersFirst) {
          Label(
            text(.foldersFirst),
            systemImage: putsFoldersFirst ? "checkmark.circle.fill" : "circle"
          )
        }
        .accessibilityLabel(text(putsFoldersFirst ? .disableFoldersFirst : .enableFoldersFirst))

        Menu {
          Button(text(.topLeft)) {
            onSnap(.topLeft)
          }
          Button(text(.topRight)) {
            onSnap(.topRight)
          }
          Button(text(.bottomLeft)) {
            onSnap(.bottomLeft)
          }
          Button(text(.bottomRight)) {
            onSnap(.bottomRight)
          }
          Divider()
          Button(text(.center)) {
            onSnap(.center)
          }
        } label: {
          Label(text(.snapGlass), systemImage: "rectangle.split.2x2")
        }
        .disabled(!canSnap)
      } label: {
        Image(systemName: "ellipsis.circle")
          .frame(width: 20, height: 20)
      }
      .menuStyle(.borderlessButton)
      .fixedSize()
      .help(text(.windowOptions))
      .accessibilityLabel(text(.windowOptions))

      if showsReconnect {
        Button(action: onReconnect) {
          Image(systemName: "arrow.triangle.2.circlepath")
            .frame(width: 20, height: 20)
        }
        .disabled(!canReconnect)
        .help(text(.reconnectFolder))
        .accessibilityLabel(text(.reconnectFolder))
      }
    }
    .buttonStyle(.plain)
    .controlSize(.small)
  }

}

enum DesktopGlassPositionResetResult: Hashable, Sendable {
  case updated
  case noGlasses
  case busy
  case noAvailableScreen
  case failed
}

@MainActor
final class DesktopGlassPanelCoordinator: NSObject, NSWindowDelegate {
  private final class DesktopGlassPanel: NSPanel {
    let glassID: GlassID
    var suppressPlacementPersistence = false
    var windowControlsAccessoryController: NSTitlebarAccessoryViewController?

    init(glassID: GlassID, contentRect: NSRect) {
      self.glassID = glassID
      super.init(
        contentRect: contentRect,
        styleMask: [.titled, .resizable, .fullSizeContentView],
        backing: .buffered,
        defer: false
      )
    }
  }

  private struct PanelRecord {
    let panel: DesktopGlassPanel
    var persistenceTask: Task<Void, Never>?
  }

  private let model: SchneeGlassWorkspaceModel
  private let windowPreferences: DesktopGlassWindowPreferences
  private var panels: [GlassID: PanelRecord] = [:]
  private var visibilityState = DesktopGlassVisibilityState()
  private let visibilityProfiles = WorkspaceVisibilityProfiles()
  private var isPanelCreationSuppressed = false
  private var isTerminationFlushStarted = false
  private var isStopped = false
  private var isApplyingLayout = false
  private var layoutRevision: UInt64 = 0
  private var topologyRevision: UInt64 = 0
  private var lastAppliedLayout: GlassLayoutPreview?
  private let wallpaperStore: WallpaperAssetStore?
  private let wallpaperReader = SelectedWallpaperReader()
  private var wallpaperRestoreTask: Task<Void, Never>?
  private var attemptedWallpaperRestores: [GlassID: UUID] = [:]
  private let wallpaperNormalizer = WallpaperImageNormalizer()
  private var sessionWallpapers: [GlassID: NSImage] = [:]
  private var draftWallpaper: (id: GlassID, image: NSImage)?
  private var isImportingWallpaper = false

  init(
    model: SchneeGlassWorkspaceModel,
    windowPreferences: DesktopGlassWindowPreferences = DesktopGlassWindowPreferences(),
    wallpaperStore: WallpaperAssetStore? = nil
  ) {
    self.model = model
    self.windowPreferences = windowPreferences
    self.wallpaperStore = wallpaperStore
    super.init()
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(screenParametersDidChange(_:)),
      name: NSApplication.didChangeScreenParametersNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(applicationWillTerminate(_:)),
      name: NSApplication.willTerminateNotification,
      object: nil
    )
  }

  func reconcileWindowPreferencesWithCurrentGlasses() {
    guard !isStopped,
      model.hasAuthoritativeConfigurationSnapshot
    else {
      return
    }

    let currentIDs = Set(model.glasses.map(\.id))
    windowPreferences.retainPreferences(onlyFor: currentIDs)
    visibilityState.retainGlasses(currentIDs)
    sessionWallpapers = sessionWallpapers.filter { currentIDs.contains($0.key) }
    attemptedWallpaperRestores = attemptedWallpaperRestores.filter { currentIDs.contains($0.key) }
  }

  func sync() {
    guard !isStopped, !isApplyingLayout else {
      return
    }

    reconcileWindowPreferencesWithCurrentGlasses()

    let entriesByID = Dictionary(uniqueKeysWithValues: model.glasses.map { ($0.id, $0) })

    for glassID in panels.keys where entriesByID[glassID] == nil {
      removePanel(glassID: glassID)
    }

    for entry in model.glasses {
      guard let placement = entry.placement else {
        continue
      }

      if panels[entry.id] == nil {
        guard !isPanelCreationSuppressed else {
          continue
        }
        createPanel(for: entry, placement: placement)
      } else {
        updatePanel(for: entry, placement: placement)
      }
    }
    scheduleWallpaperRestore()
  }

  func showAll() {
    guard !isStopped, !model.isMutatingConfiguration else {
      return
    }

    isPanelCreationSuppressed = false
    visibilityState.showAll()
    sync()
    for record in panels.values {
      record.panel.orderFrontRegardless()
    }
  }

  func hideAll() {
    guard !isStopped, !model.isMutatingConfiguration else {
      return
    }

    visibilityState.hideAll()
    for record in panels.values {
      record.panel.orderOut(nil)
    }
  }

  func toggleAllVisibility() {
    guard !isStopped,
      !model.isMutatingConfiguration,
      !model.glasses.isEmpty
    else {
      return
    }

    let presentableIDs = Set(model.glasses.filter { $0.placement != nil }.map(\.id))
    guard !presentableIDs.isEmpty else {
      return
    }
    if visibilityState.shouldShowAllOnToggle(presentableIDs: presentableIDs) {
      showAll()
    } else {
      hideAll()
    }
  }

  var canChangeVisibilityProfile: Bool {
    !isStopped && !isApplyingLayout && !isPanelCreationSuppressed
      && !isTerminationFlushStarted && model.canMutateConfiguration
      && model.glasses.allSatisfy { $0.interactionState == .idle }
  }

  func saveVisibilityProfile(_ slot: WorkspaceVisibilityProfileSlot) -> Bool {
    guard canChangeVisibilityProfile else {
      return false
    }
    let ids = Set(
      model.glasses.compactMap { entry in
        entry.placement != nil && panels[entry.id]?.panel.isVisible == true
          ? entry.id : nil
      })
    return visibilityProfiles.save(ids, to: slot)
  }

  func restoreVisibilityProfile(_ slot: WorkspaceVisibilityProfileSlot) -> Bool {
    guard canChangeVisibilityProfile, let ids = visibilityProfiles.load(slot) else {
      return false
    }
    let current = Set(model.glasses.filter { $0.placement != nil }.map(\.id))
    guard visibilityState.applyProfile(visibleIDs: ids, currentIDs: current) else {
      return false
    }
    sync()
    for (id, record) in panels {
      if visibilityState.presentsPanel(for: id) {
        record.panel.orderFrontRegardless()
      } else {
        record.panel.orderOut(nil)
      }
    }
    return true
  }

  var canChangeIndividualVisibility: Bool {
    !isStopped && !isPanelCreationSuppressed && model.canMutateConfiguration
  }

  func setIndividualVisibility(_ visible: Bool, for glassID: GlassID) {
    guard canChangeIndividualVisibility,
      model.glasses.contains(where: { $0.id == glassID && $0.placement != nil })
    else {
      return
    }

    let didUpdate = visibilityState.setVisible(
      visible,
      for: glassID,
      currentIDs: Set(model.glasses.map(\.id))
    )
    guard didUpdate else {
      return
    }

    sync()
    if visible {
      panels[glassID]?.panel.orderFrontRegardless()
    } else {
      panels[glassID]?.panel.orderOut(nil)
    }
  }

  /// Only visible, already-persisted Glasses wholly contained in the main display
  /// participate. Never move an unrelated display or a hidden panel.
  private func captureLayout() -> GlassLayoutSnapshot? {
    guard !isStopped, !isApplyingLayout, model.canMutateConfiguration,
      let screen = NSScreen.main ?? NSScreen.screens.first
    else {
      return nil
    }
    let frame = screen.visibleFrame
    var states: [GlassID: GlassLayoutState] = [:]
    for entry in model.glasses {
      guard let panel = panels[entry.id]?.panel, panel.isVisible,
        panel.screen == screen
      else {
        continue
      }
      guard !panel.inLiveResize, frame.contains(panel.frame),
        let placement = entry.placement,
        Self.framesApproximatelyEqual(panel.frame, Self.frame(for: placement)),
        case .idle = entry.interactionState
      else {
        return nil
      }
      states[entry.id] = GlassLayoutState(
        id: entry.id, placement: placement,
        isPositionLocked: windowPreferences.isPositionLocked(for: entry.id))
    }
    return GlassLayoutSnapshot(
      revision: layoutRevision,
      topologyRevision: topologyRevision,
      display: GlassLayoutDisplay(
        x: frame.minX, y: frame.minY, width: frame.width, height: frame.height,
        displayHint: screen.localizedName),
      glasses: states
    )
  }

  func copyableLayoutJSON() throws -> String {
    guard let snapshot = captureLayout() else {
      throw GlassLayoutPreviewError.staleRevision
    }
    let inspection = try InspectGlassLayoutUseCase.execute(
      snapshot: snapshot, grantedIDs: Set(snapshot.glasses.keys))
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    return String(decoding: try encoder.encode(inspection), as: UTF8.self)
  }

  func prepareImportedLayout(data: Data) throws -> GlassLayoutPreview {
    guard let snapshot = captureLayout() else {
      throw GlassLayoutPreviewError.staleRevision
    }
    return try ImportedGlassLayoutPlanning.preview(data: data, snapshot: snapshot)
  }

  func prepareArrangement(columns: Int?) throws -> GlassLayoutPreview {
    guard let snapshot = captureLayout(), !snapshot.glasses.isEmpty else {
      throw GlassLayoutPlanningError.invalidTargetCount
    }
    let ids = model.glasses.map(\.id).filter { snapshot.glasses[$0] != nil }
    let count = ids.count
    // nil = horizontal row, 0 = automatic grid, 1 = vertical column.
    let requested = columns ?? count
    let actual = requested == 0 ? Int(ceil(sqrt(Double(count)))) : requested
    return try GlassLayoutPreview.grid(targetIDs: ids, snapshot: snapshot, columns: actual)
  }

  func prepareLayoutUndo() throws -> GlassLayoutPreview {
    guard let previous = lastAppliedLayout, let snapshot = captureLayout() else {
      throw GlassLayoutPreviewError.staleRevision
    }
    return try previous.inverse(snapshot: snapshot)
  }

  func applyLayout(_ preview: GlassLayoutPreview, isUndo: Bool) async -> Bool {
    guard let snapshot = captureLayout() else {
      return false
    }
    do {
      try preview.revalidate(against: snapshot)
    } catch {
      return false
    }

    // Freeze only target panels while the existing configuration mutation gate
    // owns the commit. Preserve their original interaction flags.
    var frozen: [(DesktopGlassPanel, Bool, Bool)] = []
    for state in preview.before {
      guard let panel = panels[state.id]?.panel else {
        return false
      }
      frozen.append((panel, panel.isMovable, panel.ignoresMouseEvents))
    }
    isApplyingLayout = true
    for (panel, _, _) in frozen {
      panels[panel.glassID]?.persistenceTask?.cancel()
      panels[panel.glassID]?.persistenceTask = nil
      panel.isMovable = false
      panel.ignoresMouseEvents = true
    }

    let result = await model.commitGlassLayout(preview: preview, snapshot: snapshot)
    for (panel, movable, ignored) in frozen {
      panel.isMovable = movable
      panel.ignoresMouseEvents = ignored
    }
    isApplyingLayout = false
    guard result == .updated else {
      lastAppliedLayout = nil
      sync()
      return false
    }

    layoutRevision &+= 1
    sync()
    // A display may disappear while saving. Persistence and AppKit are not one
    // transaction. Report failure rather than claiming an exact on-screen result.
    guard topologyRevision == snapshot.topologyRevision,
      preview.after.allSatisfy({ target in
        guard let panel = panels[target.id]?.panel else {
          return false
        }
        return Self.framesApproximatelyEqual(panel.frame, Self.frame(for: target.placement))
      })
    else {
      lastAppliedLayout = nil
      return false
    }
    lastAppliedLayout = isUndo ? nil : preview
    return true
  }

  func resetPositionsOnMainDisplay() async -> DesktopGlassPositionResetResult {
    guard !isStopped else {
      return .failed
    }
    guard !model.glasses.isEmpty else {
      return .noGlasses
    }
    guard !model.isMutatingConfiguration else {
      return .busy
    }
    guard let screen = NSScreen.main ?? NSScreen.screens.first else {
      return .noAvailableScreen
    }

    let items = model.glasses.map {
      GlassPlacementResetItem(id: $0.id, currentPlacement: $0.placement)
    }
    let planned: [GlassID: GlassPlacement]
    do {
      planned = try GlassPlacementResetPlanner.plan(
        items: items,
        visibleFrame: screen.visibleFrame,
        displayHint: screen.localizedName
      )
    } catch {
      return .failed
    }

    cancelPendingPlacementPersistence()

    switch await model.resetGlassPositions(placements: planned) {
    case .updated:
      lastAppliedLayout = nil
      layoutRevision &+= 1
      sync()
      showAll()
      return .updated
    case .noGlasses:
      return .noGlasses
    case .busy:
      return .busy
    case .failed:
      return .failed
    }
  }

  /// Persists the current on-screen placement before AppKit reaches final synchronous teardown.
  ///
  /// This bypasses the normal move/resize debounce so a Quit immediately after user interaction
  /// cannot discard the latest frame.
  func flushPlacementsForTermination() async {
    guard !isStopped, !isTerminationFlushStarted else {
      return
    }
    isTerminationFlushStarted = true

    var pendingPlacements: [(GlassID, GlassPlacement)] = []
    pendingPlacements.reserveCapacity(panels.count)
    var cancelledPersistenceTasks: [Task<Void, Never>] = []
    cancelledPersistenceTasks.reserveCapacity(panels.count)

    for glassID in Array(panels.keys) {
      guard var record = panels[glassID],
        let persistenceTask = record.persistenceTask
      else {
        continue
      }

      // Termination supersedes the normal debounce. Otherwise a move or resize immediately before
      // Quit is cancelled by final panel teardown and the latest placement is lost.
      persistenceTask.cancel()
      cancelledPersistenceTasks.append(persistenceTask)
      record.persistenceTask = nil
      panels[glassID] = record

      guard let placement = Self.placement(for: record.panel) else {
        continue
      }
      pendingPlacements.append((glassID, placement))
    }

    // A debounce task may already be inside model persistence when Quit starts. Cancellation alone
    // does not prove its MainActor cleanup has released the configuration-mutation gate, so join
    // every cancelled task before making the final placement write.
    for task in cancelledPersistenceTasks {
      await task.value
    }

    for (glassID, placement) in pendingPlacements {
      // Configuration mutations were quiesced before this flush and cancelled debounce tasks have
      // now finished. Make one final conditional persistence attempt without entering the normal
      // busy-retry loop.
      _ = await model.persistPlacement(
        glassID: glassID,
        placement: placement
      )
    }
  }

  /// Removes the current Desktop Glass surface and prevents \`sync()\` from recreating panels
  /// until \`showAll()\` explicitly resumes presentation.
  ///
  /// Recovery uses this as a quiescence boundary before configuration replacement so an
  /// observation-driven \`sync()\` cannot recreate interactive panels while the transaction is
  /// suspended on persistence I/O.
  func closeAll() {
    isPanelCreationSuppressed = true
    let records = Array(panels.values)
    panels.removeAll(keepingCapacity: false)
    for record in records {
      record.persistenceTask?.cancel()
      record.panel.delegate = nil
      record.panel.close()
    }
  }

  func stop() {
    guard !isStopped else {
      return
    }
    isStopped = true
    wallpaperRestoreTask?.cancel()
    wallpaperRestoreTask = nil
    sessionWallpapers.removeAll()
    draftWallpaper = nil
    NotificationCenter.default.removeObserver(self)
    closeAll()
  }

  func windowDidMove(_ notification: Notification) {
    guard !isStopped,
      let panel = notification.object as? DesktopGlassPanel,
      !panel.suppressPlacementPersistence
    else {
      return
    }

    layoutRevision &+= 1
    let constrainedFrame = DesktopGlassDragConstraint.constrainedFrame(
      requestedFrame: panel.frame,
      visibleFrames: NSScreen.screens.map(\.visibleFrame),
      preferredVisibleFrame: panel.screen?.visibleFrame ?? NSScreen.main?.visibleFrame
    )
    if !Self.framesApproximatelyEqual(panel.frame, constrainedFrame) {
      panel.suppressPlacementPersistence = true
      panel.setFrame(constrainedFrame, display: true)
      panel.suppressPlacementPersistence = false
    }

    schedulePlacementPersistence(for: panel, delayNanoseconds: 350_000_000)
  }

  func windowDidEndLiveResize(_ notification: Notification) {
    guard !isStopped,
      let panel = notification.object as? DesktopGlassPanel,
      !panel.suppressPlacementPersistence
    else {
      return
    }
    layoutRevision &+= 1
    schedulePlacementPersistence(for: panel, delayNanoseconds: 150_000_000)
  }

  func windowWillClose(_ notification: Notification) {
    guard let panel = notification.object as? DesktopGlassPanel else {
      return
    }
    panels[panel.glassID]?.persistenceTask?.cancel()
    panels[panel.glassID] = nil
  }

  @objc
  private func screenParametersDidChange(_ notification: Notification) {
    topologyRevision &+= 1
    sync()
  }

  @objc
  private func applicationWillTerminate(_ notification: Notification) {
    stop()
  }

  private func createPanel(
    for entry: GlassWorkspaceEntry,
    placement: GlassPlacement
  ) {
    let requestedFrame = Self.frame(for: placement)
    let displayFrame = recoveredDisplayFrame(requestedFrame)
    let panel = DesktopGlassPanel(glassID: entry.id, contentRect: displayFrame)

    configure(panel, for: entry)
    panel.delegate = self
    panel.contentView = NSHostingView(
      rootView: desktopGlassView(for: entry.id)
    )
    configureWindowControlsAccessory(for: panel, entry: entry)

    panels[entry.id] = PanelRecord(panel: panel, persistenceTask: nil)
    if visibilityState.presentsPanel(for: entry.id) {
      panel.orderFront(nil)
    }
  }

  private func updatePanel(
    for entry: GlassWorkspaceEntry,
    placement: GlassPlacement
  ) {
    guard let record = panels[entry.id] else {
      return
    }

    configure(record.panel, for: entry)
    configureWindowControlsAccessory(for: record.panel, entry: entry)

    let persistedFrame = Self.frame(for: placement)
    let desiredFrame = recoveredDisplayFrame(persistedFrame)
    if !record.panel.inLiveResize,
      !Self.framesApproximatelyEqual(record.panel.frame, desiredFrame)
    {
      record.panel.suppressPlacementPersistence = true
      record.panel.setFrame(desiredFrame, display: true)
      record.panel.suppressPlacementPersistence = false
    }
  }

  private func configure(
    _ panel: DesktopGlassPanel,
    for entry: GlassWorkspaceEntry
  ) {
    panel.title = entry.title
    panel.titleVisibility = .hidden
    panel.titlebarAppearsTransparent = true
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = true
    panel.isReleasedWhenClosed = false
    panel.hidesOnDeactivate = false
    let isPositionLocked = windowPreferences.isPositionLocked(for: entry.id)
    panel.isMovable = !isPositionLocked
    panel.isMovableByWindowBackground = !isPositionLocked
    panel.minSize = NSSize(
      width: GlassPlacement.minimumWidth,
      height: GlassPlacement.minimumHeight
    )
    panel.level = windowPreferences.keepsOnTop(entry.id) ? .floating : .normal
    panel.alphaValue = 1

    panel.standardWindowButton(.closeButton)?.isHidden = true
    panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
    panel.standardWindowButton(.zoomButton)?.isHidden = true

    if entry.showOnAllSpaces {
      panel.collectionBehavior.insert(.canJoinAllSpaces)
    } else {
      panel.collectionBehavior.remove(.canJoinAllSpaces)
    }
  }

  private func configureWindowControlsAccessory(
    for panel: DesktopGlassPanel,
    entry: GlassWorkspaceEntry
  ) {
    let glassID = panel.glassID
    let showsReconnect = Self.showsReconnect(for: entry)
    let rootView = DesktopGlassWindowControls(
      isPositionLocked: windowPreferences.isPositionLocked(for: glassID),
      keepsOnTop: windowPreferences.keepsOnTop(glassID),
      showsOnAllSpaces: entry.showOnAllSpaces,
      opacityPreset: windowPreferences.opacityPreset(for: glassID),
      backgroundMaterial: windowPreferences.backgroundMaterial(for: glassID),
      usesCompactFileTiles: windowPreferences.usesCompactFileTiles(for: glassID),
      fileSortPreference: windowPreferences.fileSortPreference(for: glassID),
      putsFoldersFirst: windowPreferences.putsFoldersFirst(for: glassID),
      showsReconnect: showsReconnect,
      canReconnect: showsReconnect && model.canReconnectSource(glassID: glassID),
      canRevealConnectedFolder:
        Self.allowsConnectedFolderAction(for: entry)
        && model.canRevealConnectedFolder(glassID: glassID),
      canRename: model.canRenameGlass(glassID: glassID),
      canChangeSpacesBehavior: model.canChangeSpacesBehavior(glassID: glassID),
      canSnap: !model.isMutatingConfiguration && !windowPreferences.isPositionLocked(for: glassID),
      onTogglePositionLock: { [weak self] in
        self?.togglePositionLock(for: glassID)
      },
      onToggleKeepOnTop: { [weak self] in
        self?.toggleKeepOnTop(for: glassID)
      },
      onToggleSpacesBehavior: { [weak self] in
        guard let self,
          let currentEntry = self.model.glasses.first(where: { $0.id == glassID })
        else {
          return
        }
        Task {
          await self.model.setShowOnAllSpaces(
            glassID: glassID,
            showOnAllSpaces: !currentEntry.showOnAllSpaces
          )
        }
      },
      onSetOpacity: { [weak self] preset in
        self?.setOpacityPreset(preset, for: glassID)
      },
      onSetMaterial: { [weak self] material in
        self?.setBackgroundMaterial(material, for: glassID)
      },
      onEditAppearance: { [weak self] in
        self?.promptForAppearance(glassID: glassID)
      },
      hasSessionWallpaper: sessionWallpapers[glassID] != nil
        || windowPreferences.wallpaperAssetID(for: glassID) != nil,
      wallpaperScaling: windowPreferences.wallpaperScaling(for: glassID),
      onSetWallpaperScaling: { [weak self] scaling in
        self?.setWallpaperScaling(scaling, for: glassID)
      },
      onChooseWallpaper: { [weak self] in
        Task { @MainActor in
          await self?.chooseSessionWallpaper(glassID: glassID)
        }
      },
      onClearWallpaper: { [weak self] in
        self?.clearSessionWallpaper(glassID: glassID)
      },
      onToggleCompactFileTiles: { [weak self] in
        self?.toggleCompactFileTiles(for: glassID)
      },
      onSetFileSort: { [weak self] preference in
        self?.setFileSortPreference(preference, for: glassID)
      },
      onToggleFoldersFirst: { [weak self] in
        self?.toggleFoldersFirst(for: glassID)
      },
      onReconnect: { [weak self] in
        guard let self else {
          return
        }
        Task {
          await self.model.reconnectGlassSource(glassID: glassID)
        }
      },
      onRevealConnectedFolder: { [weak self] in
        self?.model.revealConnectedFolder(glassID: glassID)
      },
      onLaunchFolder: { [weak self] destination in
        guard let self else {
          return
        }
        Task { @MainActor in
          let result = await self.model.launchConnectedFolder(
            glassID: glassID, destination: destination)
          guard result != .handedOff else {
            return
          }
          let locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
          let alert = NSAlert()
          alert.alertStyle = .warning
          alert.messageText = SchneeGlassPanelText.launchFailed.resolve(locale: locale)
          alert.informativeText = SchneeGlassPanelText.launchFailedDetail.resolve(locale: locale)
          alert.addButton(withTitle: "OK")
          alert.runModal()
        }
      },
      onRename: { [weak self] in
        self?.promptForRename(glassID: glassID)
      },
      onSnap: { [weak self] preset in
        self?.snapGlass(glassID: glassID, preset: preset)
      }
    )

    if let controller = panel.windowControlsAccessoryController {
      controller.view = NSHostingView(rootView: rootView)
      return
    }

    let controller = NSTitlebarAccessoryViewController()
    controller.layoutAttribute = .left
    controller.view = NSHostingView(rootView: rootView)
    panel.addTitlebarAccessoryViewController(controller)
    panel.windowControlsAccessoryController = controller
  }

  private func desktopGlassView(
    for glassID: GlassID,
    previewMaterial: GlassBackgroundMaterial? = nil,
    previewOpacity: DesktopGlassOpacityPreset? = nil
  ) -> SchneeGlassDesktopGlassView {
    SchneeGlassDesktopGlassView(
      model: model,
      glassID: glassID,
      fileGridDensity:
        windowPreferences.usesCompactFileTiles(for: glassID) ? .compact : .comfortable,
      fileSortOrder: Self.presentationSortOrder(
        for: windowPreferences.fileSortPreference(for: glassID)
      ),
      foldersFirst: windowPreferences.putsFoldersFirst(for: glassID),
      backgroundMaterial: previewMaterial ?? windowPreferences.backgroundMaterial(for: glassID),
      backgroundOpacity: (previewOpacity ?? windowPreferences.opacityPreset(for: glassID)).rawValue,
      wallpaperImage: previewMaterial == nil ? displayedWallpaper(for: glassID) : nil,
      wallpaperScaling: windowPreferences.wallpaperScaling(for: glassID),
      persistedDisplayMode: windowPreferences.usesListDisplay(for: glassID) ? .list : .grid,
      onDisplayModeChange: { [weak self] mode in
        self?.setFileDisplayMode(mode, for: glassID)
      }
    )
  }

  private func setFileDisplayMode(_ mode: GlassFileDisplayMode, for glassID: GlassID) {
    guard !isStopped,
      !isTerminationFlushStarted,
      model.hasAuthoritativeConfigurationSnapshot,
      !model.isMutatingConfiguration,
      let panel = panels[glassID]?.panel,
      let entry = model.glasses.first(where: { $0.id == glassID }),
      case .idle = entry.interactionState
    else {
      return
    }

    windowPreferences.setUsesListDisplay(mode == .list, for: glassID)
    refreshDesktopGlassContent(for: panel)
  }

  private func refreshDesktopGlassContent(
    for panel: DesktopGlassPanel,
    previewMaterial: GlassBackgroundMaterial? = nil,
    previewOpacity: DesktopGlassOpacityPreset? = nil
  ) {
    let rootView = desktopGlassView(
      for: panel.glassID, previewMaterial: previewMaterial, previewOpacity: previewOpacity)
    if let hostingView = panel.contentView as? NSHostingView<SchneeGlassDesktopGlassView> {
      hostingView.rootView = rootView
    } else {
      panel.contentView = NSHostingView(rootView: rootView)
    }
  }

  private func snapGlass(
    glassID: GlassID,
    preset: DesktopGlassSnapPreset
  ) {
    guard !isApplyingLayout, !model.isMutatingConfiguration,
      !windowPreferences.isPositionLocked(for: glassID),
      let panel = panels[glassID]?.panel,
      let screen = panel.screen ?? NSScreen.main ?? NSScreen.screens.first
    else {
      return
    }

    let snappedFrame = DesktopGlassSnapPlanner.frame(
      currentFrame: panel.frame,
      visibleFrame: screen.visibleFrame,
      preset: preset
    )
    panel.suppressPlacementPersistence = true
    panel.setFrame(snappedFrame, display: true)
    layoutRevision &+= 1
    panel.suppressPlacementPersistence = false
    schedulePlacementPersistence(for: panel, delayNanoseconds: 0)
  }

  private func promptForRename(glassID: GlassID) {
    guard model.canRenameGlass(glassID: glassID),
      let entry = model.glasses.first(where: { $0.id == glassID })
    else {
      return
    }

    let locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
    let textField = NSTextField(string: entry.title)
    textField.setAccessibilityLabel(SchneeGlassPanelText.glassName.resolve(locale: locale))
    textField.frame = NSRect(x: 0, y: 0, width: 280, height: 24)

    let alert = NSAlert()
    alert.messageText = SchneeGlassPanelText.renameTitle.resolve(locale: locale)
    alert.informativeText = SchneeGlassPanelText.renameDetail.resolve(locale: locale)
    alert.accessoryView = textField
    alert.addButton(withTitle: SchneeGlassPanelText.renameAction.resolve(locale: locale))
    alert.addButton(withTitle: SchneeGlassPanelText.cancel.resolve(locale: locale))

    guard alert.runModal() == .alertFirstButtonReturn else {
      return
    }

    let proposedTitle = textField.stringValue
    Task {
      await model.renameGlass(
        glassID: glassID,
        title: proposedTitle
      )
    }
  }

  private func togglePositionLock(for glassID: GlassID) {
    guard let panel = panels[glassID]?.panel else {
      return
    }

    guard !isApplyingLayout else {
      return
    }
    layoutRevision &+= 1
    let isLocked = !windowPreferences.isPositionLocked(for: glassID)
    windowPreferences.setPositionLocked(isLocked, for: glassID)
    panel.isMovable = !isLocked
    panel.isMovableByWindowBackground = !isLocked
    guard let entry = model.glasses.first(where: { $0.id == glassID }) else {
      return
    }
    configureWindowControlsAccessory(for: panel, entry: entry)
  }

  private func setOpacityPreset(
    _ preset: DesktopGlassOpacityPreset,
    for glassID: GlassID
  ) {
    guard let panel = panels[glassID]?.panel else {
      return
    }

    windowPreferences.setOpacityPreset(preset, for: glassID)
    refreshDesktopGlassContent(for: panel)
    guard let entry = model.glasses.first(where: { $0.id == glassID }) else {
      return
    }
    configureWindowControlsAccessory(for: panel, entry: entry)
  }

  private func setBackgroundMaterial(
    _ material: GlassBackgroundMaterial,
    for glassID: GlassID
  ) {
    guard let panel = panels[glassID]?.panel,
      let entry = model.glasses.first(where: { $0.id == glassID })
    else {
      return
    }

    guard !isImportingWallpaper else {
      return
    }
    sessionWallpapers[glassID] = nil
    windowPreferences.setWallpaperAssetID(nil, for: glassID)
    windowPreferences.setBackgroundMaterial(material, for: glassID)
    refreshDesktopGlassContent(for: panel)
    configureWindowControlsAccessory(for: panel, entry: entry)
  }

  private func scheduleWallpaperRestore() {
    guard wallpaperRestoreTask == nil, !isImportingWallpaper, !isStopped,
      !isTerminationFlushStarted, model.hasAuthoritativeConfigurationSnapshot,
      let wallpaperStore
    else {
      return
    }
    let pending = windowPreferences.wallpaperAssetIDs().filter { id, asset in
      panels[id] != nil && sessionWallpapers[id] == nil && attemptedWallpaperRestores[id] != asset
    }
    guard !pending.isEmpty else {
      return
    }
    wallpaperRestoreTask = Task { @MainActor [weak self] in
      guard let self else {
        return
      }
      defer { self.wallpaperRestoreTask = nil }
      for (id, asset) in pending {
        guard !Task.isCancelled, !self.isStopped, !self.isTerminationFlushStarted,
          let panel = self.panels[id]?.panel,
          self.windowPreferences.wallpaperAssetID(for: id) == asset
        else {
          continue
        }
        self.attemptedWallpaperRestores[id] = asset
        do {
          guard let data = try await wallpaperStore.load(id: asset) else {
            continue
          }
          let normalized = try await self.wallpaperNormalizer.restorePNG(data)
          guard !Task.isCancelled, !self.isStopped, !self.isTerminationFlushStarted,
            self.panels[id]?.panel === panel,
            self.windowPreferences.wallpaperAssetID(for: id) == asset,
            self.sessionWallpapers[id] == nil,
            let image = NSImage(data: normalized.pngData),
            let entry = self.model.glasses.first(where: { $0.id == id })
          else {
            continue
          }
          self.sessionWallpapers[id] = image
          self.refreshDesktopGlassContent(for: panel)
          self.configureWindowControlsAccessory(for: panel, entry: entry)
        } catch {
          // Keep the material fallback and saved reference; never log image bytes or paths.
          continue
        }
      }
    }
  }

  private func displayedWallpaper(for id: GlassID) -> NSImage? {
    if let draftWallpaper, draftWallpaper.id == id {
      return draftWallpaper.image
    }
    return sessionWallpapers[id]
  }

  private func setWallpaperScaling(_ scaling: GlassWallpaperScaling, for glassID: GlassID) {
    guard !isStopped, !isTerminationFlushStarted, !isImportingWallpaper,
      model.canMutateConfiguration,
      let panel = panels[glassID]?.panel,
      let entry = model.glasses.first(where: { $0.id == glassID }),
      case .idle = entry.interactionState,
      sessionWallpapers[glassID] != nil || windowPreferences.wallpaperAssetID(for: glassID) != nil
    else {
      return
    }
    windowPreferences.setWallpaperScaling(scaling, for: glassID)
    refreshDesktopGlassContent(for: panel)
    configureWindowControlsAccessory(for: panel, entry: entry)
  }

  private func clearSessionWallpaper(glassID: GlassID) {
    guard !isImportingWallpaper, let panel = panels[glassID]?.panel,
      let entry = model.glasses.first(where: { $0.id == glassID })
    else {
      return
    }
    sessionWallpapers[glassID] = nil
    windowPreferences.setWallpaperAssetID(nil, for: glassID)
    refreshDesktopGlassContent(for: panel)
    configureWindowControlsAccessory(for: panel, entry: entry)
  }

  private func chooseSessionWallpaper(glassID: GlassID) async {
    guard !isImportingWallpaper, wallpaperRestoreTask == nil,
      !isStopped, !isTerminationFlushStarted,
      model.canMutateConfiguration,
      let panel = panels[glassID]?.panel,
      let entry = model.glasses.first(where: { $0.id == glassID }),
      case .idle = entry.interactionState
    else {
      return
    }
    let locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
    // Temporary preview limit; no automatic eviction of existing selections.
    let activeIDs = Set(sessionWallpapers.keys).union(windowPreferences.wallpaperAssetIDs().keys)
    guard
      activeIDs.contains(glassID)
        || activeIDs.count < DesktopGlassWindowPreferences.maximumWallpaperReferences
    else {
      showWallpaperFailure(locale: locale)
      return
    }
    isImportingWallpaper = true
    defer {
      draftWallpaper = nil
      isImportingWallpaper = false
      if panels[glassID]?.panel === panel {
        refreshDesktopGlassContent(for: panel)
        if let current = model.glasses.first(where: { $0.id == glassID }) {
          configureWindowControlsAccessory(for: panel, entry: current)
        }
      }
    }

    let picker = NSOpenPanel()
    picker.canChooseFiles = true
    picker.canChooseDirectories = false
    picker.allowsMultipleSelection = false
    picker.resolvesAliases = false
    picker.allowedContentTypes = [.png, .jpeg]
    guard picker.runModal() == .OK, let url = picker.url else {
      return
    }
    let material = windowPreferences.backgroundMaterial(for: glassID)
    let opacity = windowPreferences.opacityPreset(for: glassID)
    let originalAsset = windowPreferences.wallpaperAssetID(for: glassID)
    do {
      let bytes = try await wallpaperReader.read(url)
      let normalized = try await wallpaperNormalizer.normalize(bytes)
      guard !isStopped, !isTerminationFlushStarted, model.canMutateConfiguration,
        panels[glassID]?.panel === panel,
        let current = model.glasses.first(where: { $0.id == glassID }),
        case .idle = current.interactionState,
        windowPreferences.backgroundMaterial(for: glassID) == material,
        windowPreferences.opacityPreset(for: glassID) == opacity,
        let image = NSImage(data: normalized.pngData)
      else {
        showWallpaperFailure(locale: locale)
        return
      }
      draftWallpaper = (glassID, image)
      refreshDesktopGlassContent(for: panel)
      let confirmation = NSAlert()
      confirmation.messageText = SchneeGlassPanelText.chooseSessionWallpaper.resolve(locale: locale)
      confirmation.informativeText =
        SchneeGlassPanelText.sessionWallpaperDetail.resolve(locale: locale)
      confirmation.addButton(
        withTitle: SchneeGlassPanelText.useSessionWallpaper.resolve(locale: locale))
      confirmation.addButton(withTitle: SchneeGlassPanelText.cancel.resolve(locale: locale))
      if wallpaperStore != nil {
        confirmation.addButton(
          withTitle: SchneeGlassPanelText.appearanceSave.resolve(locale: locale))
      }
      let decision = confirmation.runModal()
      guard decision == .alertFirstButtonReturn || decision == .alertThirdButtonReturn else {
        return
      }
      guard !isStopped, !isTerminationFlushStarted, model.canMutateConfiguration,
        panels[glassID]?.panel === panel,
        let latest = model.glasses.first(where: { $0.id == glassID }),
        case .idle = latest.interactionState,
        windowPreferences.backgroundMaterial(for: glassID) == material,
        windowPreferences.opacityPreset(for: glassID) == opacity
      else {
        showWallpaperFailure(locale: locale)
        return
      }
      guard windowPreferences.wallpaperAssetID(for: glassID) == originalAsset else {
        showWallpaperFailure(locale: locale)
        return
      }
      if decision == .alertThirdButtonReturn, let wallpaperStore {
        let asset = try await wallpaperStore.insertOrReuse(normalizedPNG: normalized.pngData)
        guard !isStopped, !isTerminationFlushStarted, model.canMutateConfiguration,
          panels[glassID]?.panel === panel,
          let latest = model.glasses.first(where: { $0.id == glassID }),
          case .idle = latest.interactionState,
          windowPreferences.backgroundMaterial(for: glassID) == material,
          windowPreferences.opacityPreset(for: glassID) == opacity,
          windowPreferences.wallpaperAssetID(for: glassID) == originalAsset,
          windowPreferences.setWallpaperAssetID(asset, for: glassID)
        else {
          // An immutable orphan may remain. Keep the prior reference.
          showWallpaperFailure(locale: locale)
          return
        }
      }
      sessionWallpapers[glassID] = image
    } catch is CancellationError {
      return
    } catch {
      showWallpaperFailure(locale: locale)
    }
  }

  private func showWallpaperFailure(locale: Locale) {
    let alert = NSAlert()
    alert.alertStyle = .warning
    alert.messageText = SchneeGlassPanelText.sessionWallpaperFailure.resolve(locale: locale)
    alert.addButton(withTitle: "OK")
    alert.runModal()
  }

  private func promptForAppearance(glassID: GlassID) {
    guard !isImportingWallpaper, !isStopped, !isTerminationFlushStarted,
      model.canMutateConfiguration,
      let panel = panels[glassID]?.panel,
      let entry = model.glasses.first(where: { $0.id == glassID }),
      case .idle = entry.interactionState
    else {
      return
    }

    let material = windowPreferences.backgroundMaterial(for: glassID)
    let opacity = windowPreferences.opacityPreset(for: glassID)
    let originalAsset = windowPreferences.wallpaperAssetID(for: glassID)
    let originalImage = sessionWallpapers[glassID]
    let locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
    let editor = DesktopGlassAppearanceEditor(
      material: material, opacity: opacity, locale: locale
    ) {
      [weak self, weak panel] selectedMaterial, selectedOpacity in
      guard let self, let panel, self.panels[glassID]?.panel === panel else {
        return
      }
      self.refreshDesktopGlassContent(
        for: panel, previewMaterial: selectedMaterial == material ? nil : selectedMaterial,
        previewOpacity: selectedOpacity)
    }

    let alert = NSAlert()
    alert.messageText = SchneeGlassPanelText.appearanceStudio.resolve(locale: locale)
    alert.informativeText = SchneeGlassPanelText.appearancePreviewDetail.resolve(locale: locale)
    alert.accessoryView = editor.content
    alert.addButton(withTitle: SchneeGlassPanelText.appearanceSave.resolve(locale: locale))
    alert.addButton(withTitle: SchneeGlassPanelText.cancel.resolve(locale: locale))
    let result = alert.runModal()

    guard panels[glassID]?.panel === panel else {
      return
    }
    // Always restore the committed appearance on Cancel or a changed target.
    defer {
      refreshDesktopGlassContent(for: panel)
      if let current = model.glasses.first(where: { $0.id == glassID }) {
        configureWindowControlsAccessory(for: panel, entry: current)
      }
    }
    guard result == .alertFirstButtonReturn else {
      return
    }
    guard !isStopped, !isTerminationFlushStarted, model.canMutateConfiguration,
      let current = model.glasses.first(where: { $0.id == glassID }),
      case .idle = current.interactionState,
      !isImportingWallpaper,
      windowPreferences.backgroundMaterial(for: glassID) == material,
      windowPreferences.opacityPreset(for: glassID) == opacity,
      windowPreferences.wallpaperAssetID(for: glassID) == originalAsset,
      sessionWallpapers[glassID] === originalImage
    else {
      let failure = NSAlert()
      failure.alertStyle = .warning
      failure.messageText = SchneeGlassPanelText.appearanceConflict.resolve(locale: locale)
      failure.addButton(withTitle: "OK")
      failure.runModal()
      return
    }

    let selection = editor.selection
    let replacesWallpaper = windowPreferences.applyAppearanceSelection(
      material: selection.material, opacity: selection.opacity, for: glassID)
    if replacesWallpaper {
      sessionWallpapers[glassID] = nil
    }
  }

  private func toggleCompactFileTiles(for glassID: GlassID) {
    guard let panel = panels[glassID]?.panel else {
      return
    }

    let usesCompactFileTiles = !windowPreferences.usesCompactFileTiles(for: glassID)
    windowPreferences.setUsesCompactFileTiles(usesCompactFileTiles, for: glassID)
    refreshDesktopGlassContent(for: panel)
    guard let entry = model.glasses.first(where: { $0.id == glassID }) else {
      return
    }
    configureWindowControlsAccessory(for: panel, entry: entry)
  }

  private func setFileSortPreference(
    _ preference: DesktopGlassFileSortPreference,
    for glassID: GlassID
  ) {
    guard let panel = panels[glassID]?.panel else {
      return
    }

    windowPreferences.setFileSortPreference(preference, for: glassID)
    refreshDesktopGlassContent(for: panel)
    guard let entry = model.glasses.first(where: { $0.id == glassID }) else {
      return
    }
    configureWindowControlsAccessory(for: panel, entry: entry)
  }

  private func toggleFoldersFirst(for glassID: GlassID) {
    guard let panel = panels[glassID]?.panel else {
      return
    }

    let foldersFirst = !windowPreferences.putsFoldersFirst(for: glassID)
    windowPreferences.setFoldersFirst(foldersFirst, for: glassID)
    refreshDesktopGlassContent(for: panel)
    guard let entry = model.glasses.first(where: { $0.id == glassID }) else {
      return
    }
    configureWindowControlsAccessory(for: panel, entry: entry)
  }

  private func toggleKeepOnTop(for glassID: GlassID) {
    guard let panel = panels[glassID]?.panel else {
      return
    }

    let keepsOnTop = !windowPreferences.keepsOnTop(glassID)
    windowPreferences.setKeepsOnTop(keepsOnTop, for: glassID)
    panel.level = keepsOnTop ? .floating : .normal
    guard let entry = model.glasses.first(where: { $0.id == glassID }) else {
      return
    }
    configureWindowControlsAccessory(for: panel, entry: entry)
  }

  private func removePanel(glassID: GlassID) {
    guard let record = panels.removeValue(forKey: glassID) else {
      return
    }
    record.persistenceTask?.cancel()
    windowPreferences.removePositionLock(for: glassID)
    windowPreferences.removeKeepOnTop(for: glassID)
    windowPreferences.removeOpacityPreset(for: glassID)
    windowPreferences.removeBackgroundMaterial(for: glassID)
    sessionWallpapers[glassID] = nil
    attemptedWallpaperRestores[glassID] = nil
    windowPreferences.setWallpaperAssetID(nil, for: glassID)
    windowPreferences.setWallpaperScaling(.fill, for: glassID)
    windowPreferences.removeCompactFileTiles(for: glassID)
    windowPreferences.removeFileSortPreference(for: glassID)
    windowPreferences.removeFoldersFirst(for: glassID)
    record.panel.delegate = nil
    record.panel.close()
  }

  private func cancelPendingPlacementPersistence() {
    for glassID in Array(panels.keys) {
      guard var record = panels[glassID] else {
        continue
      }
      record.persistenceTask?.cancel()
      record.persistenceTask = nil
      panels[glassID] = record
    }
  }

  private func schedulePlacementPersistence(
    for panel: DesktopGlassPanel,
    delayNanoseconds: UInt64
  ) {
    guard !isTerminationFlushStarted else {
      return
    }

    let glassID = panel.glassID
    panels[glassID]?.persistenceTask?.cancel()

    guard let placement = Self.placement(for: panel) else {
      return
    }

    let task = Task { @MainActor [weak self] in
      guard let self else {
        return
      }

      do {
        try await Task.sleep(nanoseconds: delayNanoseconds)
      } catch {
        return
      }

      guard !Task.isCancelled, !isStopped else {
        return
      }

      await model.persistPlacementWhenAvailable(
        glassID: glassID,
        placement: placement
      )
    }

    panels[glassID]?.persistenceTask = task
  }

  private func recoveredDisplayFrame(_ requestedFrame: NSRect) -> NSRect {
    DesktopGlassFrameCalculator.recoveredFrame(
      requestedFrame: requestedFrame,
      visibleFrames: NSScreen.screens.map(\.visibleFrame),
      preferredVisibleFrame: NSScreen.main?.visibleFrame
    )
  }

  private static func presentationSortOrder(
    for preference: DesktopGlassFileSortPreference
  ) -> DesktopGlassFileSortOrder {
    switch preference {
    case .nameAscending:
      return .nameAscending
    case .modifiedNewest:
      return .modifiedNewest
    case .sizeLargest:
      return .sizeLargest
    }
  }

  private static func showsReconnect(for entry: GlassWorkspaceEntry) -> Bool {
    if case .unavailable = entry.contentState {
      return true
    }
    return false
  }

  private static func allowsConnectedFolderAction(for entry: GlassWorkspaceEntry) -> Bool {
    switch entry.contentState {
    case .loading, .ready, .empty:
      return true
    case .unavailable, .failed:
      return false
    }
  }

  private static func placement(for panel: DesktopGlassPanel) -> GlassPlacement? {
    let frame = panel.frame
    return try? GlassPlacement(
      x: frame.origin.x,
      y: frame.origin.y,
      width: frame.width,
      height: frame.height,
      displayHint: panel.screen?.localizedName
    )
  }

  private static func frame(for placement: GlassPlacement) -> NSRect {
    NSRect(
      x: placement.x,
      y: placement.y,
      width: placement.width,
      height: placement.height
    )
  }

  private static func framesApproximatelyEqual(_ lhs: NSRect, _ rhs: NSRect) -> Bool {
    abs(lhs.origin.x - rhs.origin.x) < 0.5 && abs(lhs.origin.y - rhs.origin.y) < 0.5
      && abs(lhs.width - rhs.width) < 0.5 && abs(lhs.height - rhs.height) < 0.5
  }
}

@MainActor
private final class DesktopGlassAppearanceEditor: NSObject {
  private let materialPicker = NSPopUpButton()
  private let opacityPicker = NSPopUpButton()
  private let preview: @MainActor (GlassBackgroundMaterial, DesktopGlassOpacityPreset) -> Void
  let content = NSStackView()

  var selection: (material: GlassBackgroundMaterial, opacity: DesktopGlassOpacityPreset) {
    let materials = GlassBackgroundMaterial.allCases
    let opacities = DesktopGlassOpacityPreset.allCases
    let materialIndex = materialPicker.indexOfSelectedItem
    let opacityIndex = opacityPicker.indexOfSelectedItem
    let material = materials.indices.contains(materialIndex) ? materials[materialIndex] : .regular
    let opacity = opacities.indices.contains(opacityIndex) ? opacities[opacityIndex] : .full
    return (material, opacity)
  }

  init(
    material: GlassBackgroundMaterial,
    opacity: DesktopGlassOpacityPreset,
    locale: Locale,
    preview: @escaping @MainActor (GlassBackgroundMaterial, DesktopGlassOpacityPreset) -> Void
  ) {
    self.preview = preview
    super.init()
    let labels: [SchneeGlassPanelText] = [
      .materialRegular, .materialThin, .materialThick, .materialSolid,
      .materialAurora, .materialMidnight, .materialRose,
    ]
    materialPicker.addItems(withTitles: labels.map { $0.resolve(locale: locale) })
    opacityPicker.addItems(withTitles: DesktopGlassOpacityPreset.allCases.map(\.percentageLabel))
    materialPicker.selectItem(at: GlassBackgroundMaterial.allCases.firstIndex(of: material) ?? 0)
    opacityPicker.selectItem(at: DesktopGlassOpacityPreset.allCases.firstIndex(of: opacity) ?? 0)
    materialPicker.setAccessibilityLabel(
      SchneeGlassPanelText.backgroundMaterial.resolve(locale: locale))
    opacityPicker.setAccessibilityLabel(
      SchneeGlassPanelText.opacity(percentage: "", locale: locale))
    for picker in [materialPicker, opacityPicker] {
      picker.target = self
      picker.action = #selector(selectionChanged(_:))
    }
    content.orientation = .vertical
    content.alignment = .leading
    content.spacing = 8
    content.addArrangedSubview(
      NSTextField(labelWithString: SchneeGlassPanelText.backgroundMaterial.resolve(locale: locale)))
    content.addArrangedSubview(materialPicker)
    content.addArrangedSubview(
      NSTextField(labelWithString: SchneeGlassPanelText.opacity(percentage: "", locale: locale)))
    content.addArrangedSubview(opacityPicker)
    content.frame = NSRect(x: 0, y: 0, width: 320, height: 112)
  }

  @objc private func selectionChanged(_ sender: NSPopUpButton) {
    let value = selection
    preview(value.material, value.opacity)
  }
}
