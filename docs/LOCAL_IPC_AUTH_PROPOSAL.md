# Local layout IPC implementation gate (Proposed, owner decision required)

Extends ADR-0013 and the existing offline MCP/clipboard handoff. Does not authorize an endpoint or change entitlements. Primary requirement: an external AI controls only SchneeGlass-owned windows and explicitly granted actions, never Finder, arbitrary processes, user files or other apps.

## Alternatives and decision

| Candidate | Benefit | Required evidence before adoption |
| --- | --- | --- |
| OS-mediated XPC | Potential native peer identity and lifecycle | Signed app/standalone client rendezvous inside current sandbox, actual peer identity provenance, disconnect and denial evidence |
| Private local Unix socket | Potential compatibility with existing CLI/MCP adapters | Current sandbox supports private endpoint and connecting client; verified peer + native pairing; symlink/endpoint ownership and cleanup proof |
| Existing clipboard | Already user-mediated and offline | Retain as fallback; no claim of live operation |

Prefer OS-mediated candidate only after a signed isolated proof. No assumed service-name entitlement, network entitlement, socket path, unsandboxed helper or peer API availability. Same UID/PID, client-provided identity or UUID alone never authenticates. Do not install dependencies or modify production targets until owner approves the transport ADR.

## Message and authority contract

- Transport owns authenticated session identity; grant scope is a server-held set of Glass IDs and allowed action IDs. Native UI confirms pairing and target scope. Client cannot set its identity or grant. Disconnect/revoke invalidates all its approvals.
- First slice only read-only scoped inspection, plan preview and native-confirmed layout apply. Advertise only actually available capability IDs. No shell, raw path/bookmark, folder permission, arbitrary appearance mutation, or external-window control.
- Existing offline v1 plan is a proposal only. Trusted snapshot contains revision and topology revision; approval registry binds before/after to authenticated session and scope for 30 seconds, one use. Revalidate exact current state in serialized owner immediately before commit. Apply cannot be retried automatically on unknown outcome.
- New versioned envelope with bounded input (at most existing 1 MiB), bounded outstanding requests and explicit unsupported-method/invalid/denied/conflict/busy/unknown result. Agree specific byte and queue budgets before production. Avoid untrusted payload logging and personal display names. Do not reuse client-provided correlation IDs as approval authority.
- Return actual read-back state or explicit partial/unknown. Persistence remains the existing CAS path; preserve source/session/other settings. No direct JSON/UserDefaults write by external clients.

## Independent gated slices

1. Isolated signed transport/auth PoC: synthetic messages, same-user unpaired peer rejection, invalid/oversized frame, peer substitution, disconnect, denial, repeated consume, bounded concurrency. macOS 15/26 separate evidence. No product app IPC.
2. Read-only native snapshot adapter: scope projection, stale topology, no path/bookmark/secret leakage, main actor ownership and disconnect.
3. Native confirmation and grant lifecycle: exact preview, expiry and replay, denied lock/busy/recovery, no write on rejection.
4. Apply/read-back through existing serialized coordinator: cancellation, human drag, screen removal, CAS failure, partial OS update and safe compensation. Multi-display planner output is not an authorization.
5. MCP stdio client adapter; advertise only proven methods, compatibility smoke with actual client. No background unattended approval.

All steps initially NOT RUN. Existing offline CLI/MCP remains usable if the gate is NO-GO. No live endpoint, approval or transport implementation is implied by this proposal.

## Reconciliation with adopted OpenSpec planning structure

The OpenSpec planning files integrated by #692 are the current proposed gate contracts, not adopted transport ADRs. Read [IPC evaluation](../openspec/changes/evaluate-authenticated-local-ipc/proposal.md), [live layout](../openspec/changes/add-scoped-live-layout-actions/proposal.md), [threat model](../openspec/planning/THREAT_MODEL.md), [capabilities](../openspec/planning/CAPABILITY_MATRIX.md), and [execution contract](../openspec/planning/EXECUTION_CONTRACT.md). This document supplements those proposals with transport alternatives; no separate authority or duplicate implementation lane.

Observation and actions have independent peer verification, endpoint, credential, pairing and scope. Proof is bounded to the exact OS, client, distribution signature and entitlement set. Privacy Mode must precede live export/apply, which rejects new requests and invalidates unconsumed approvals while privacy is active. Distinguish rejected, committed_and_verified, committed_degraded and unknown; approval consumption is not success. A completed NO-GO or INCONCLUSIVE experiment does not unblock product integration. The owner must adopt the exact transport ADR with evidence; no live endpoint or authority is granted by merging this proposed note.
