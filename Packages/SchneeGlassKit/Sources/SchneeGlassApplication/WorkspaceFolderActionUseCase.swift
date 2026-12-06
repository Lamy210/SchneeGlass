import Foundation

@MainActor
public final class WorkspaceFolderActionUseCase {
  private let actor: any WorkspaceFileActing
  private let launcher: (any WorkspaceFolderLaunching)?

  public init(actor: any WorkspaceFileActing, launcher: (any WorkspaceFolderLaunching)? = nil) {
    self.actor = actor
    self.launcher = launcher
  }

  public func launchConnectedFolder(
    url: URL, destination: FolderLaunchDestination
  ) async -> FolderLaunchResult {
    guard url.isFileURL, let launcher else {
      return .unavailable
    }
    return await launcher.launch(url: url.standardizedFileURL, destination: destination)
  }

  public func revealConnectedFolder(url: URL) {
    actor.reveal(url: url.standardizedFileURL)
  }
}
