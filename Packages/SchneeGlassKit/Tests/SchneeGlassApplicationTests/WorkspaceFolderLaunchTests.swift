import Foundation
import Testing

@testable import SchneeGlassApplication

@MainActor
private final class LaunchFixture: WorkspaceFileActing, WorkspaceFolderLaunching {
  var launched: [URL] = []
  var destinations: [FolderLaunchDestination] = []
  var result: FolderLaunchResult = .handedOff

  func open(url: URL) -> Bool { false }
  func reveal(url: URL) {}

  func launch(url: URL, destination: FolderLaunchDestination) async -> FolderLaunchResult {
    launched.append(url)
    destinations.append(destination)
    return result
  }
}

@Test
@MainActor
func folderLaunchPassesOnlyStandardizedFileURLAndTypedDestination() async {
  let fixture = LaunchFixture()
  let action = WorkspaceFolderActionUseCase(actor: fixture, launcher: fixture)
  let input = URL(fileURLWithPath: "/tmp/Projects/../A space;name", isDirectory: true)
  let result = await action.launchConnectedFolder(url: input, destination: .terminal)
  #expect(result == .handedOff)
  #expect(fixture.launched == [input.standardizedFileURL])
  #expect(fixture.destinations == [.terminal])
}

@Test
@MainActor
func folderLaunchRejectsNonFileURLAndMissingAdapter() async throws {
  let fixture = LaunchFixture()
  let action = WorkspaceFolderActionUseCase(actor: fixture, launcher: fixture)
  let url = try #require(URL(string: "https://example.invalid"))
  let result = await action.launchConnectedFolder(url: url, destination: .terminal)
  #expect(result == .unavailable)
  #expect(fixture.launched.isEmpty)
  let withoutAdapter = WorkspaceFolderActionUseCase(actor: fixture)
  let missing = await withoutAdapter.launchConnectedFolder(
    url: URL(fileURLWithPath: "/tmp"), destination: .visualStudioCode)
  #expect(missing == .unavailable)
}
