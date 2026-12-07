# Offline layout CLI — P1 preliminary adapter

Build: swift build --package-path Packages/SchneeGlassKit --product schneeglassctl

Run: swift run --package-path Packages/SchneeGlassKit schneeglassctl plan-grid < request.json

Supply a JSON object containing inspection (v1 InspectGlassLayoutUseCase result), targetIDs (UUID array), columns (integer), optional margin and gap (logical points). It returns versioned JSON with before/after rectangles in the inspection coordinate system, preserving revision and topologyRevision. Input is limited to 1 MiB, target IDs to 64, inspection to 256. Errors use stderr and exit code 2; successful plans use stdout. No raw input is printed on failure.

This is an offline planning command, not live app IPC, not an MCP server and not an authorization grant. It has no access to user folders, stored configuration, live windows, credentials or shell commands. It cannot apply changes. GUI export/plan import is available; authenticated live IPC remains unimplemented. macOS CI and actual executable smoke test still required.

## Explicit rectangles

`schneeglassctl plan-rects` reads an object with `inspection` and `targets`, an array of objects with `id` and `frame` (`x`, `y`, `width`, `height`). Frames use the same display-local top-left logical-point coordinates. Up to eight changes, matching the native import limit. Locked, unknown, duplicate, malformed or out-of-bounds targets are rejected; overlap with other Glasses is allowed. Returns the same v1 before/after plan. The existing app menu can import this JSON for user confirmation and live revalidation; the CLI does not apply it. All inspection data is untrusted.
