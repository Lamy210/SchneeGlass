# External folder launch (P1)

The panel options menu offers explicit Terminal.app and VS Code folder handoff from an idle connected Glass. Only predefined destinations and the existing connected-folder URL are used. NSWorkspace Launch Services receives a file URL, never a constructed shell command, AppleScript, or untrusted application identifier. No permission expansion or arbitrary process execution. Missing app, non-file URL and unavailable connection fail without fallback execution. The external app has its own permissions and may modify files independently.

A successful completion means Launch Services accepted the handoff, not that the app opened the desired working directory. Native QA on macOS 15/26 must verify Terminal working directory, VS Code workspace behavior, special-character paths, disconnected volumes, app-not-installed and sandbox behavior. Embedded PTY, arbitrary editor registration, CLI/MCP access and unattended launch are out of scope for this slice.

Apple API: https://developer.apple.com/documentation/appkit/nsworkspace/open(_:withapplicationat:configuration:completionhandler:)
