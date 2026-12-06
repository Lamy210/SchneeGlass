import Darwin
import Foundation
import SchneeGlassPOSIXSupport
import Testing

@Test
func physicalStateStoreBoundedReadRejectsOversizeWithoutChangingData() throws {
    let root = FileManager.default.temporaryDirectory
        .appendingPathComponent("schneeglass-bounded-state-\(UUID().uuidString)", isDirectory: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let store = PhysicalStateStore(rootURL: root)
    let bytes = Data(repeating: 7, count: 65_537)
    try store.writeAtomically(bytes, named: "asset.bin")

    #expect(try store.readRegularFile(named: "asset.bin", maximumBytes: 65_537) == bytes)
    #expect(throws: PhysicalStateStoreError.ioFailure(EFBIG)) {
        try store.readRegularFile(named: "asset.bin", maximumBytes: 65_536)
    }
    #expect(throws: PhysicalStateStoreError.ioFailure(EINVAL)) {
        try store.readRegularFile(named: "asset.bin", maximumBytes: -1)
    }
    #expect(try store.readRegularFile(named: "asset.bin") == bytes)
    #expect(try store.readRegularFile(named: "missing.bin", maximumBytes: 0) == nil)
}
