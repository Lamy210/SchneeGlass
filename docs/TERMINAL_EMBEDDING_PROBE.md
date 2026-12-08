# Embedded terminal sandbox feasibility gate

First isolated executable probe: bash Tools/TerminalProbe/run.sh. On macOS, builds a temporary Swift executable, ad-hoc signs it using the app's existing entitlements, verifies the signature and checks the sandbox entitlement in-process. Attempts openpty and a bounded, fixed slave-to-master byte roundtrip with deterministic descriptor cleanup. A denied PTY is an explicit failure; no sandbox bypass, network, arbitrary command, shell, user folder access or production integration.

This is a preliminary device/entitlement probe, not proof of the bundled app's runtime sandbox behavior, process inheritance, interactive shell, IME, resize, scrollback, clipboard security, terminal escape handling, or child process cleanup. Run on macOS 15/26; record exit status and OS/toolchain version. No test has run merely by committing this harness.

Candidate SwiftTerm's LocalProcessTerminalView documentation warns that its shell is limited under sandbox: https://github.com/migueldeicaza/SwiftTerm/blob/main/Sources/SwiftTerm/Mac/MacLocalTerminalView.swift . Its upstream clipboard behavior also needs review; do not enable unrestricted clipboard read/write, OSC commands, automatic links or network features. SwiftTerm version/license/transitive dependencies and architecture approval remain separate. Next isolated gate: fixed child process only, timeout/reap, inherited descriptors and actual signed app test, synthetic ANSI/IME fixtures. A generic shell may modify selected user files even in sandbox; require separate product authority ADR before any arbitrary command capability. Keep external Terminal as default until the full gate passes.
## CI execution

Terminal Sandbox Feasibility runs the isolated probe on macOS 15 and 26 when the probe, its workflow, or the app entitlements change. It is also manually dispatchable. Both results are reported independently; denied PTY, signing failure, compiler failure or timeout stays a failed job. This is a separate experimental workflow, not a replacement for Bootstrap CI or release/actual app QA. A runner pass does not establish interactive terminal feasibility or authorize shell execution.

## First CI observation and retry

Run 47657419355: macOS 15.8.2 / Xcode 16.4 and macOS 26.7.2 / Xcode 26.6 both compiled and signed the standalone executable, but its execution terminated with SIGTRAP (exit 133) without a PTY result. Root cause is unknown. This is not evidence that openpty is denied or supported. Retry with a conventional temporary .app bundle, distinct CFBundleIdentifier and matching signing identifier, unchanged application entitlements, and fixed stderr stage markers before entitlement inspection and after PTY allocation. Do not infer success from signing or suppress a nonzero exit. No production application or permissions changed. The diagnostic bundle may create its own sandbox container; it does not reuse the product's identifier or state.

References: https://developer.apple.com/documentation/bundleresources/placing-content-in-a-bundle and https://developer.apple.com/documentation/security/accessing-files-from-the-macos-app-sandbox .

## Bidirectional raw-mode follow-up

The isolated probe attempts fixed slave-to-master and master-to-slave byte transfers after setting the private PTY to raw mode, each with the existing bounded poll deadline. Both stage markers and PASS are required; no shell, child process, network, product target or entitlement changes. This is still a synthetic device test, not interactive terminal feasibility. Previous successful CI applies to the old one-way probe only. Next separate gate: fixed signed child process with timeout/reap and explicit inherited-descriptor checks.

## Bidirectional CI observation — 2026-12-08 JST

Run [47930831097](https://github.com/Lamy210/SchneeGlass/actions/runs/47930831097) failed on macOS 15 and 26. Both compiled, verified the signature and runtime sandbox entitlement, and allocated a PTY, then returned descriptorSetupFailed(1) and exit 1. The original shared error did not distinguish fcntl, tcgetattr, or tcsetattr; errno 1 is EPERM, but its exact source and reason are not yet established. No input/output roundtrip was reported. The follow-up separates those operations and records fixed stage markers. Keep the bidirectional gate failing if any required syscall fails. Do not relax sandbox or fall back to claiming interactive support. External Terminal remains the supported path.
