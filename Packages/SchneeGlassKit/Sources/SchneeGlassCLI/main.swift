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
  print("Usage: schneeglassctl plan-grid < request.json | mcp-stdio")
  print("Offline layout planning only; no app access or window changes.")
} else if args == ["mcp-stdio"] {
  do {
    try runOfflineMCP()
  } catch {
    errorMessage("mcp_transport_failed")
    exit(2)
  }
} else if args == ["plan-grid"] {
  do {
    let request = try JSONDecoder().decode(OfflineGlassLayoutRequest.self, from: readInput())
    let plan = try OfflineGlassLayoutPlanning.plan(request)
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
