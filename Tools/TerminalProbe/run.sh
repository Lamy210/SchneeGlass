#!/usr/bin/env bash
set -euo pipefail
if [[ "$(uname -s)" != Darwin ]]; then
  echo "macOS required" >&2
  exit 2
fi
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/schneeglass-pty-probe.XXXXXX")"
trap 'rm -rf -- "$WORK"' EXIT
xcrun swiftc -swift-version 6 "$ROOT/Tools/TerminalProbe/main.swift" -o "$WORK/terminal-probe"
codesign --force --sign - --entitlements "$ROOT/App/SchneeGlass.entitlements" "$WORK/terminal-probe"
codesign --verify --strict "$WORK/terminal-probe"
"$WORK/terminal-probe"
