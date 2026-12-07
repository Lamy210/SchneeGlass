# AI layout inspection contract (internal v1)

Related: #653 AI01/AI02/AI04, #654 layout preview. This PR provides the first machine-readable read projection, not an enabled MCP or CLI server.

- Trusted caller supplies the authoritative single-display snapshot and already-authorized Glass IDs; no self-asserted client grants. Empty grant exposes no Glass items. Display geometry itself needs a separate read grant at the future API boundary.
- Version 1 reports logical points relative to the selected display usable frame, top-left origin; revision and topology revision are decimal strings to avoid loss of UInt64 precision in JSON clients. Negative/off-screen positions are truthful; not clamped. Stable UUID order. Maximum 256 visible items; overflow is rejected rather than silently truncated.
- Only IDs, rectangles, position lock and revision/coordinate metadata. No source, bookmarks, absolute paths, names, titles, display hints, file contents or credentials. Invalid numeric or inconsistent granted state is rejected; unauthorized items are not inspected.
- No app wiring, IPC, auth service, writes, permissions, new dependencies or release changes. Future transport must authenticate clients, scope display access, obtain fresh authoritative state and map errors. Do not use decoded output as authority.
- Tests cover coordinate conversion/negative origins, off-screen coordinates, lock and grant filtering, empty grants, JSON round trip/redaction and nonfinite state. Full macOS CI required.
