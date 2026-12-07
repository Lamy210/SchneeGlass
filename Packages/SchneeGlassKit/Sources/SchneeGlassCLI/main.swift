import Darwin
import Foundation
import SchneeGlassApplication

private let inputLimit = 1_048_576

private enum CLIError: Error {
  case inputTooLarge
  case invalidOutput
}

private func readInput() throws -> Data {
  var data = Data()
  while let next = try FileHandle.standardInput.read(upToCount: 16_384), !next.isEmpty {
    guard data.count <= inputLimit - next.count else {
      throw CLIError.inputTooLarge
    }
    data.append(next)
  }
  return data
}

private func errorMessage(_ message: String) {
  FileHandle.standardError.write(Data((message + "\n").utf8))
}

let args = Array(CommandLine.arguments.dropFirst())
if args == ["--help"] || args.isEmpty {
  print("Usage: schneeglassctl plan-grid | plan-rects | mcp-stdio")
  print("Planning commands read request JSON from stdin.")
  print("Offline layout planning only; no app access or window changes.")
} else if args == ["mcp-stdio"] {
  do {
    try runOfflineMCP()
  } catch {
    errorMessage("mcp_transport_failed")
    exit(2)
  }
} else if args == ["plan-grid"] || args == ["plan-rects"] {
  do {
    let data = try readInput()
    let decoder = JSONDecoder()
    let plan: OfflineGlassLayoutPlan
    if args == ["plan-grid"] {
      let request = try decoder.decode(OfflineGlassLayoutRequest.self, from: data)
      plan = try OfflineGlassLayoutPlanning.plan(request)
    } else {
      let request = try decoder.decode(OfflineExplicitLayoutRequest.self, from: data)
      plan = try OfflineGlassLayoutPlanning.planExplicit(request)
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let bytes = try encoder.encode(plan)
    guard let output = String(data: bytes, encoding: .utf8) else {
      throw CLIError.invalidOutput
    }
    print(output)
  } catch {
    errorMessage("invalid_request_or_unavailable_layout")
    exit(2)
  }
} else {
  errorMessage("unsupported_command")
  exit(2)
}
