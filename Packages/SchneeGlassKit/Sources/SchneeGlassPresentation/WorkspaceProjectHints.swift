import FileDomain
import Foundation

/// Positive hints from the already-loaded direct children, not a repository
/// probe, manifest parser or filesystem authorization check.
enum WorkspaceProjectHint: String, CaseIterable, Hashable {
  case git = "Git (.git)"
  case node = "Node.js (package.json)"
  case typescript = "TypeScript (tsconfig.json)"
  case deno = "Deno (deno.json)"
  case flutterDart = "Dart / Flutter (pubspec.yaml)"
  case ruby = "Ruby (Gemfile)"
  case dotnet = ".NET (global.json / *.sln / *.csproj)"
  case swift = "Swift (Package.swift)"
  case rust = "Rust (Cargo.toml)"
  case python = "Python (pyproject.toml)"
  case go = "Go (go.mod)"
  case elixir = "Elixir (mix.exs)"
  case nix = "Nix (flake.nix)"
  case maven = "Maven (pom.xml)"
  case gradle = "Gradle (build.gradle)"
  case docker = "Docker (Dockerfile)"

  static func detect(in snapshot: FolderSnapshot) -> [Self] {
    var hints: Set<Self> = []
    for item in snapshot.items {
      guard item.url.isFileURL,
        item.url.standardizedFileURL.deletingLastPathComponent()
          == snapshot.folderIdentity.standardizedURL
      else {
        continue
      }
      let name = item.url.lastPathComponent
      if name == ".git", item.kind == .directory || item.kind == .regular {
        hints.insert(.git)
        continue
      }
      guard item.kind == .regular else {
        continue
      }
      switch name {
      case "package.json": hints.insert(.node)
      case "tsconfig.json": hints.insert(.typescript)
      case "deno.json", "deno.jsonc": hints.insert(.deno)
      case "pubspec.yaml": hints.insert(.flutterDart)
      case "Gemfile": hints.insert(.ruby)
      case "global.json": hints.insert(.dotnet)
      case "Package.swift": hints.insert(.swift)
      case "Cargo.toml": hints.insert(.rust)
      case "pyproject.toml": hints.insert(.python)
      case "go.mod": hints.insert(.go)
      case "mix.exs": hints.insert(.elixir)
      case "flake.nix": hints.insert(.nix)
      case "pom.xml": hints.insert(.maven)
      case "build.gradle", "build.gradle.kts": hints.insert(.gradle)
      case "Dockerfile": hints.insert(.docker)
      default:
        if name.hasSuffix(".sln") || name.hasSuffix(".csproj") {
          hints.insert(.dotnet)
        }
      }
    }
    return allCases.filter { hints.contains($0) }
  }
}
