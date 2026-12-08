import CoreFoundation
import Foundation

/// An isolated subset of MCP 2025-11-25 for explicit offline layout data.
/// No connection to the running application, file system, network, or shell.
public struct OfflineLayoutMCP {
  public static let maximumMessageBytes = 1_048_576
  private enum Phase {
    case initial
    case initializing
    case ready
  }
  private var phase = Phase.initial

  public init() {}

  public mutating func respond(to data: Data) throws -> Data? {
    guard data.count <= Self.maximumMessageBytes else {
      return try failure(id: NSNull(), code: -32600, message: "Invalid Request")
    }
    let object: Any
    do {
      object = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
    } catch {
      return try failure(id: NSNull(), code: -32700, message: "Parse error")
    }
    guard let request = object as? [String: Any],
      request["jsonrpc"] as? String == "2.0",
      let method = request["method"] as? String
    else {
      return try failure(id: NSNull(), code: -32600, message: "Invalid Request")
    }
    guard let id = request["id"] else {
      if method == "notifications/initialized", phase == .initializing {
        phase = .ready
      }
      return nil
    }
    guard Self.validID(id) else {
      return try failure(id: NSNull(), code: -32600, message: "Invalid Request")
    }

    if method == "ping" {
      return try success(id: id, result: [:])
    }
    if method == "initialize" {
      guard phase == .initial,
        let params = request["params"] as? [String: Any],
        params["protocolVersion"] is String,
        params["capabilities"] is [String: Any],
        params["clientInfo"] is [String: Any]
      else {
        return try failure(id: id, code: -32602, message: "Invalid initialization")
      }
      phase = .initializing
      return try success(
        id: id,
        result: [
          "protocolVersion": "2025-11-25",
          "capabilities": ["tools": ["listChanged": false]],
          "serverInfo": ["name": "schneeglass-offline", "version": "0.1.0"],
          "instructions": "Plans explicit input only. Cannot read or change the running app.",
        ])
    }
    guard phase == .ready else {
      return try failure(id: id, code: -32000, message: "Server not initialized")
    }

    switch method {
    case "tools/list":
      let tools = [Self.tool(explicit: false), Self.tool(explicit: true)]
      return try success(id: id, result: ["tools": tools])
    case "tools/call":
      guard let params = request["params"] as? [String: Any],
        let name = params["name"] as? String, ["plan_grid", "plan_rects"].contains(name),
        let arguments = params["arguments"] as? [String: Any]
      else {
        return try failure(id: id, code: -32602, message: "Unknown tool or arguments")
      }
      do {
        let bytes = try JSONSerialization.data(withJSONObject: arguments)
        let decoder = JSONDecoder()
        let plan: OfflineGlassLayoutPlan
        if name == "plan_grid" {
          let request = try decoder.decode(OfflineGlassLayoutRequest.self, from: bytes)
          plan = try OfflineGlassLayoutPlanning.plan(request)
        } else {
          let request = try decoder.decode(OfflineExplicitLayoutRequest.self, from: bytes)
          plan = try OfflineGlassLayoutPlanning.planExplicit(request)
        }
        let encoded = try JSONEncoder().encode(plan)
        let structured = try JSONSerialization.jsonObject(with: encoded)
        return try success(
          id: id,
          result: [
            "content": [["type": "text", "text": String(decoding: encoded, as: UTF8.self)]],
            "structuredContent": structured,
            "isError": false,
          ])
      } catch {
        return try success(
          id: id,
          result: [
            "content": [["type": "text", "text": "Invalid request or unavailable layout"]],
            "isError": true,
          ])
      }
    default:
      return try failure(id: id, code: -32601, message: "Method not found")
    }
  }

  private static func validID(_ id: Any) -> Bool {
    if id is String {
      return true
    }
    guard let number = id as? NSNumber,
      CFGetTypeID(number) != CFBooleanGetTypeID()
    else {
      return false
    }
    let value = number.doubleValue
    return value.isFinite && value.rounded() == value && abs(value) <= 9_007_199_254_740_991
  }

  private static func tool(explicit: Bool) -> [String: Any] {
    let rect: [String: Any] = [
      "type": "object",
      "required": ["x", "y", "width", "height"],
      "properties": [
        "x": ["type": "number"], "y": ["type": "number"],
        "width": ["type": "number"], "height": ["type": "number"],
      ],
    ]
    let item: [String: Any] = [
      "type": "object", "required": ["id", "frame", "isPositionLocked"],
      "properties": [
        "id": ["type": "string", "format": "uuid"], "frame": rect,
        "isPositionLocked": ["type": "boolean"],
      ],
    ]
    let inspection: [String: Any] = [
      "type": "object",
      "required": [
        "schemaVersion", "coordinateSpace", "unit", "revision",
        "topologyRevision", "visibleFrame", "glasses",
      ],
      "properties": [
        "schemaVersion": ["type": "integer", "const": 1],
        "coordinateSpace": ["const": "display_visible_frame_top_left"],
        "unit": ["const": "logical_point"],
        "revision": ["type": "string"], "topologyRevision": ["type": "string"],
        "visibleFrame": rect,
        "glasses": ["type": "array", "items": item, "maxItems": 256],
      ],
    ]
    if explicit {
      return [
        "name": "plan_rects",
        "description": "Plan explicit Glass positions and sizes from supplied inspection JSON.",
        "inputSchema": [
          "type": "object",
          "required": ["inspection", "targets"],
          "properties": [
            "inspection": inspection,
            "targets": [
              "type": "array", "minItems": 1,
              "maxItems": ImportedGlassLayoutPlanning.maximumChanges,
              "items": [
                "type": "object", "required": ["id", "frame"],
                "properties": ["id": ["type": "string", "format": "uuid"], "frame": rect],
              ],
            ],
          ],
        ],
        "annotations": [
          "readOnlyHint": true, "destructiveHint": false, "openWorldHint": false,
        ],
      ]
    }
    return [
      "name": "plan_grid",
      "description": "Plan a layout from supplied inspection JSON.",
      "inputSchema": [
        "type": "object",
        "required": ["inspection", "targetIDs", "columns"],
        "properties": [
          "inspection": inspection,
          "targetIDs": [
            "type": "array", "items": ["type": "string", "format": "uuid"],
            "minItems": 1, "maxItems": ImportedGlassLayoutPlanning.maximumChanges,
          ],
          "columns": [
            "type": "integer", "minimum": 1,
            "maximum": ImportedGlassLayoutPlanning.maximumChanges,
          ],
          "margin": ["type": "number", "minimum": 0],
          "gap": ["type": "number", "minimum": 0],
        ],
      ],
      "annotations": [
        "readOnlyHint": true, "destructiveHint": false, "openWorldHint": false,
      ],
    ]
  }

  private func success(id: Any, result: [String: Any]) throws -> Data {
    try JSONSerialization.data(
      withJSONObject: ["jsonrpc": "2.0", "id": id, "result": result], options: [.sortedKeys])
  }

  private func failure(id: Any, code: Int, message: String) throws -> Data {
    try JSONSerialization.data(
      withJSONObject: [
        "jsonrpc": "2.0", "id": id, "error": ["code": code, "message": message],
      ], options: [.sortedKeys])
  }
}
