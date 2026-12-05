import SchneeGlassDomain

public enum CommitGlassLayoutError: Error, Equatable, Sendable {
  case loadFailed
  case configurationChanged
  case invalidConfiguration
  case saveFailed
}

/// Commits a previewed subset of placements using the existing configuration CAS.
/// The caller must serialize this operation with UI layout changes and check
/// permissions, topology, busy state and approval before invoking it. This is
/// not an external API, nor an atomic transaction with AppKit window updates.
public actor CommitGlassLayoutUseCase {
  private let configurationStore: any ConditionalConfigurationPersisting

  public init(configurationStore: any ConditionalConfigurationPersisting) {
    self.configurationStore = configurationStore
  }

  @discardableResult
  public func execute(
    preview: GlassLayoutPreview,
    currentSnapshot: GlassLayoutSnapshot
  ) async throws -> [PlannedGlassLayout] {
    try Task.checkCancellation()
    try preview.revalidate(against: currentSnapshot)

    let current: [GlassConfiguration]
    do {
      current = try await configurationStore.load()
    } catch is CancellationError {
      throw CancellationError()
    } catch {
      throw CommitGlassLayoutError.loadFailed
    }
    try Task.checkCancellation()

    // Never build a dictionary from unvalidated persisted identities.
    var indices: [GlassID: Int] = [:]
    for (index, configuration) in current.enumerated() {
      guard indices.updateValue(index, forKey: configuration.id) == nil else {
        throw CommitGlassLayoutError.invalidConfiguration
      }
    }
    for state in preview.before {
      guard let index = indices[state.id],
        current[index].placement == state.placement
      else {
        // Includes unsaved human moves and deleted targets.
        throw CommitGlassLayoutError.configurationChanged
      }
    }

    var updated = current
    for target in preview.after {
      guard let index = indices[target.id] else {
        throw CommitGlassLayoutError.configurationChanged
      }
      let old = current[index]
      guard old.placement != target.placement else {
        continue
      }
      do {
        updated[index] = try GlassConfiguration(
          id: old.id,
          title: old.title,
          source: old.source,
          placement: target.placement,
          showOnAllSpaces: old.showOnAllSpaces,
          createdAt: old.createdAt
        )
      } catch {
        throw CommitGlassLayoutError.invalidConfiguration
      }
    }

    guard updated != current else {
      return preview.after
    }
    try Task.checkCancellation()
    do {
      guard try await configurationStore.save(updated, ifCurrentMatches: current) else {
        throw CommitGlassLayoutError.configurationChanged
      }
    } catch is CancellationError {
      throw CancellationError()
    } catch let error as CommitGlassLayoutError {
      throw error
    } catch {
      throw CommitGlassLayoutError.saveFailed
    }
    // Do not expose FolderSource, bookmarks or other persisted metadata to callers.
    return preview.after
  }
}
