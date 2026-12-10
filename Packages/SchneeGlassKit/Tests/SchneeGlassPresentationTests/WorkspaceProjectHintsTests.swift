import FileDomain
import Foundation
import Testing

@testable import SchneeGlassPresentation

private func projectSnapshot(_ fixtures: [(String, FileKind)]) -> FolderSnapshot {
  let root = URL(fileURLWithPath: "/tmp/fixture", isDirectory: true)
  let items = fixtures.enumerated().map { index, fixture in
    let url = root.appendingPathComponent(fixture.0)
    return GlassItem(
      id: FileIdentity(resourceIdentifier: String(index), standardizedURL: url),
      url: url, displayName: "Untrusted display label", kind: fixture.1,
      isHidden: fixture.0.hasPrefix("."))
  }
  return FolderSnapshot(
    folderIdentity: FolderIdentity(resourceIdentifier: nil, standardizedURL: root),
    items: items, isTruncated: true, generation: 1)
}

@Test
func projectHintsRecognizeMultipleMarkersAndDeduplicate() {
  let snapshot = projectSnapshot([
    ("package.json", .regular), (".git", .directory), ("Cargo.toml", .regular),
    ("build.gradle", .regular), ("build.gradle.kts", .regular), ("README.md", .regular),
  ])
  #expect(WorkspaceProjectHint.detect(in: snapshot) == [.git, .node, .rust, .gradle])
  #expect(WorkspaceProjectHint.detect(in: projectSnapshot([(".git", .regular)])) == [.git])
}

@Test
func projectHintsIgnoreLinksDirectoriesNestedMarkersAndCaseVariants() {
  let snapshot = projectSnapshot([
    ("package.json", .symbolicLink), ("Package.swift", .directory),
    ("sub/Cargo.toml", .regular), ("GO.MOD", .regular),
    (".git", .alias), ("Dockerfile", .unsupported),
  ])
  #expect(WorkspaceProjectHint.detect(in: snapshot).isEmpty)
}

@Test
func projectHintsRecognizeAdditionalDirectChildEcosystems() {
  let snapshot = projectSnapshot([
    ("tsconfig.json", .regular), ("deno.jsonc", .regular), ("pubspec.yaml", .regular),
    ("Gemfile", .regular), ("Fixture.sln", .regular), ("Fixture.csproj", .regular),
    ("global.json", .regular),
  ])
  #expect(
    WorkspaceProjectHint.detect(in: snapshot) == [
      .typescript, .deno, .flutterDart, .ruby, .dotnet,
    ])
  let ignored = projectSnapshot([
    ("tsconfig.json", .symbolicLink), ("deno.json", .directory),
    ("nested/Fixture.csproj", .regular), ("Gemfile", .alias), ("Fixture.SLN", .regular),
  ])
  #expect(WorkspaceProjectHint.detect(in: ignored).isEmpty)
}
