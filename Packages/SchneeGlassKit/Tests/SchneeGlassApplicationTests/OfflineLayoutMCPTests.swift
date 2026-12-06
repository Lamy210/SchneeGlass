import Foundation
import Testing

@testable import SchneeGlassApplication

private func mcpSend(_ json: String, to router: inout OfflineLayoutMCP) throws -> String? {
  try router.respond(to: Data(json.utf8)).map { String(decoding: $0, as: UTF8.self) }
}

@Test
func offlineMCPNegotiatesAndOnlyExposesPlanning() throws {
  var router = OfflineLayoutMCP()
  let premature = try mcpSend(
    #"{"jsonrpc":"2.0","id":1,"method":"tools/list"}"#, to: &router)
  #expect(premature?.contains("Server not initialized") == true)
  let initialize = """
    {"jsonrpc":"2.0","id":2,"method":"initialize","params":{
    "protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"fixture","version":"1"}}}
    """
  let response = try mcpSend(initialize, to: &router)
  #expect(response?.contains("2025-11-25") == true)
  let notification = try mcpSend(
    #"{"jsonrpc":"2.0","method":"notifications/initialized"}"#, to: &router)
  #expect(notification == nil)
  let tools = try mcpSend(
    #"{"jsonrpc":"2.0","id":3,"method":"tools/list"}"#, to: &router)
  #expect(tools?.contains("plan_grid") == true)
  #expect(tools?.contains("apply_layout") == false)
  let rejected = try mcpSend(
    #"{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"apply_layout"}}"#,
    to: &router)
  #expect(rejected?.contains("-32602") == true)
}

@Test
func offlineMCPRejectsMalformedRequestsWithoutEchoingInput() throws {
  var router = OfflineLayoutMCP()
  let malformed = try mcpSend("private fixture payload", to: &router)
  #expect(malformed?.contains("-32700") == true)
  #expect(malformed?.contains("private fixture payload") == false)
  let invalidID = try mcpSend(
    #"{"jsonrpc":"2.0","id":true,"method":"ping"}"#, to: &router)
  #expect(invalidID?.contains("-32600") == true)
}
