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
  #expect(tools?.contains("plan_rects") == true)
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

@Test
func offlineMCPExplicitLayoutReturnsPortablePlan() throws {
  var router = OfflineLayoutMCP()
  let initialize = """
    {"jsonrpc":"2.0","id":1,"method":"initialize","params":{
    "protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"fixture","version":"1"}}}
    """
  _ = try mcpSend(initialize, to: &router)
  _ = try mcpSend(
    #"{"jsonrpc":"2.0","method":"notifications/initialized"}"#, to: &router)
  let call = """
    {"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"plan_rects","arguments":{
    "inspection":{"schemaVersion":1,"coordinateSpace":"display_visible_frame_top_left",
    "unit":"logical_point","revision":"4","topologyRevision":"2",
    "visibleFrame":{"x":0,"y":0,"width":1000,"height":800},
    "glasses":[{"id":"00000000-0000-0000-0000-000000000001","isPositionLocked":false,
    "frame":{"x":100,"y":100,"width":360,"height":260}}]},
    "targets":[{"id":"00000000-0000-0000-0000-000000000001",
    "frame":{"x":20,"y":30,"width":500,"height":300}}]}}}
    """
  let response = try #require(mcpSend(call, to: &router))
  let json = try #require(
    JSONSerialization.jsonObject(with: Data(response.utf8)) as? [String: Any])
  let result = try #require(json["result"] as? [String: Any])
  #expect(result["isError"] as? Bool == false)
  let payload = try #require(result["structuredContent"] as? [String: Any])
  let plan = try JSONDecoder().decode(
    OfflineGlassLayoutPlan.self, from: JSONSerialization.data(withJSONObject: payload))
  #expect(plan.changes.first?.after.x == 20)
  #expect(plan.changes.first?.after.width == 500)
  #expect(plan.revision == "4")
}
