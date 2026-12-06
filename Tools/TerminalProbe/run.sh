#!/usr/bin/env bash
set -euo pipefail
if [[ "$(uname -s)" != Darwin ]]; then
  echo "macOS required" >&2
  exit 2
fi
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/schneeglass-pty-probe.XXXXXX")"
trap 'rm -rf -- "$WORK"' EXIT
APP="$WORK/SchneeGlassTerminalProbe.app"
IDENTIFIER="io.github.lamy210.schneeglass.terminal-probe"
mkdir -p "$APP/Contents/MacOS"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key>
  <string>io.github.lamy210.schneeglass.terminal-probe</string>
  <key>CFBundleExecutable</key>
  <string>terminal-probe</string>
  <key>CFBundleName</key>
  <string>SchneeGlassTerminalProbe</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0</string>
  <key>LSMinimumSystemVersion</key>
  <string>15.0</string>
</dict>
</plist>
PLIST
plutil -lint "$APP/Contents/Info.plist"
xcrun swiftc -swift-version 6 "$ROOT/Tools/TerminalProbe/main.swift" -o "$APP/Contents/MacOS/terminal-probe"
echo 'PTY_STAGE=compiled'
codesign --force --sign - --identifier "$IDENTIFIER" --entitlements "$ROOT/App/SchneeGlass.entitlements" "$APP"
codesign --verify --strict "$APP"
codesign --display --entitlements - "$APP"
echo 'PTY_STAGE=signature_verified'
set +e
"$APP/Contents/MacOS/terminal-probe"
status=$?
set -e
echo "PTY_EXIT=$status"
exit "$status"
