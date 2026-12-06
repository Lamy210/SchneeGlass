import AppKit
import Foundation
import SchneeGlassApplication

@MainActor
public final class NSWorkspaceFolderLaunchAdapter: WorkspaceFolderLaunching {
  public init() {}

  public func launch(url: URL, destination: FolderLaunchDestination) async -> FolderLaunchResult {
    guard url.isFileURL else {
      return .failed
    }
    let bundleIdentifier: String
    switch destination {
    case .terminal:
      bundleIdentifier = "com.apple.Terminal"
    case .visualStudioCode:
      bundleIdentifier = "com.microsoft.VSCode"
    }
    guard
      let applicationURL = NSWorkspace.shared.urlForApplication(
        withBundleIdentifier: bundleIdentifier)
    else {
      return .unavailable
    }

    // Launch Services acceptance does not prove the destination's working directory.
    let configuration = NSWorkspace.OpenConfiguration()
    configuration.activates = true
    return await withCheckedContinuation { continuation in
      NSWorkspace.shared.open(
        [url], withApplicationAt: applicationURL, configuration: configuration
      ) { application, error in
        continuation.resume(returning: application != nil && error == nil ? .handedOff : .failed)
      }
    }
  }
}
