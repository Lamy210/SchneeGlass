import Darwin
import Foundation
import Security

// Test-only signed process. No shell, no user file, no arbitrary command.
enum ProbeFailure: Error {
  case missingSandboxEntitlement
  case allocationFailed(Int32)
  case descriptorSetupFailed(Int32)
  case writeFailed
  case readFailed
  case timeout
  case outputMismatch
}

func stage(_ name: String) {
  FileHandle.standardError.write(Data(("PTY_STAGE=" + name + "\n").utf8))
}

func requireSandboxEntitlement() throws {
  guard let task = SecTaskCreateFromSelf(nil),
    let value = SecTaskCopyValueForEntitlement(
      task, "com.apple.security.app-sandbox" as CFString, nil) as? Bool,
    value
  else {
    throw ProbeFailure.missingSandboxEntitlement
  }
}

func probePTY() throws {
  var master: Int32 = -1
  var slave: Int32 = -1
  guard openpty(&master, &slave, nil, nil, nil) == 0 else {
    throw ProbeFailure.allocationFailed(errno)
  }
  stage("pty_allocated")
  defer {
    close(master)
    close(slave)
  }
  for descriptor in [master, slave] {
    guard fcntl(descriptor, F_SETFD, FD_CLOEXEC) != -1,
      fcntl(descriptor, F_SETFL, O_NONBLOCK) != -1
    else {
      throw ProbeFailure.descriptorSetupFailed(errno)
    }
  }
  // No newline: avoid terminal ONLCR translation; this verifies slave-to-master I/O.
  let expected = Array("schneeglass-pty-fixture".utf8)
  let written = expected.withUnsafeBytes {
    Darwin.write(slave, $0.baseAddress, $0.count)
  }
  guard written == expected.count else {
    throw ProbeFailure.writeFailed
  }
  let deadline = ProcessInfo.processInfo.systemUptime + 2
  var received: [UInt8] = []
  while received.count < expected.count {
    let remaining = deadline - ProcessInfo.processInfo.systemUptime
    guard remaining > 0 else {
      throw ProbeFailure.timeout
    }
    var descriptor = pollfd(fd: master, events: Int16(POLLIN), revents: 0)
    let ready = poll(&descriptor, 1, Int32(ceil(remaining * 1000)))
    if ready == 0 {
      throw ProbeFailure.timeout
    }
    if ready < 0 && errno == EINTR {
      continue
    }
    guard ready > 0, descriptor.revents & Int16(POLLIN) != 0 else {
      throw ProbeFailure.readFailed
    }
    var bytes = [UInt8](repeating: 0, count: expected.count - received.count)
    let count = bytes.withUnsafeMutableBytes {
      Darwin.read(master, $0.baseAddress, $0.count)
    }
    if count < 0 && (errno == EINTR || errno == EAGAIN) {
      continue
    }
    guard count > 0 else {
      throw ProbeFailure.readFailed
    }
    received.append(contentsOf: bytes.prefix(count))
  }
  guard received == expected else {
    throw ProbeFailure.outputMismatch
  }
}

do {
  stage("entered_main")
  try requireSandboxEntitlement()
  stage("entitlement_verified")
  try probePTY()
  print("PTY_PROBE=PASS")
} catch {
  // Probe inputs are fixed synthetic data; no personal path/output is logged.
  print("PTY_PROBE=FAIL \(error)")
  exit(1)
}
