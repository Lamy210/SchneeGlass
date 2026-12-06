import Foundation
import SchneeGlassApplication

enum OfflineMCPTransportError: Error {
  case messageTooLarge
  case incompleteMessage
}

func runOfflineMCP() throws {
  var router = OfflineLayoutMCP()
  var message = Data()
  let input = FileHandle.standardInput
  let output = FileHandle.standardOutput
  while let chunk = try input.read(upToCount: 8192), !chunk.isEmpty {
    for byte in chunk {
      if byte == 10 {
        if let response = try router.respond(to: message) {
          try output.write(contentsOf: response)
          try output.write(contentsOf: Data([10]))
        }
        message.removeAll(keepingCapacity: true)
      } else {
        guard message.count < OfflineLayoutMCP.maximumMessageBytes else {
          throw OfflineMCPTransportError.messageTooLarge
        }
        message.append(byte)
      }
    }
  }
  guard message.isEmpty else {
    throw OfflineMCPTransportError.incompleteMessage
  }
}
