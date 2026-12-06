import Foundation

public enum FolderLaunchDestination: String, CaseIterable, Sendable {
  case terminal
  case visualStudioCode
}

public enum FolderLaunchResult: Equatable, Sendable {
  case handedOff
  case unavailable
  case failed
}

@MainActor
public protocol WorkspaceFolderLaunching {
  func launch(url: URL, destination: FolderLaunchDestination) async -> FolderLaunchResult
}
