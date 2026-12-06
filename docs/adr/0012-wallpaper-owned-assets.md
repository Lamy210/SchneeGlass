# ADR 0012: App-owned wallpaper assets

## Status

Proposed — not a production composition or schema approval.

## Context

Image normalization (#662) reduces explicitly acquired PNG/JPEG inputs to bounded PNG bytes. Storing wallpaper images must not introduce direct UI writes, external file mutation or a new path-following authority.

## Decision proposal

Use a single WallpaperAssetStore actor in the persistence adapter under the existing application process lock, with PhysicalStateStore as the only filesystem authority (ADR 0007). Store normalized PNG payloads in Appearance/Wallpapers/<generated UUID>.png below the existing app-owned root. A typed UUID, not an external pathname, is the reference. Insert is create-only; read uses a pinned regular-file descriptor with a byte ceiling enforced before append. Existing unbounded metadata reads retain their prior behavior. A PNG signature is only a storage sanity check, not a decoder or proof of safety; the caller must normalize/validate on import and revalidate on read before rendering.

Initial conservative policy: at most 8 regular entries, including unknown/orphaned files, and 24 MiB per inserted payload. Nominal app-managed committed payload capacity <=192 MiB under single-instance ownership; temporary files and external interference are not included, and this is not a system-wide disk quota. No automatic cleanup, overwrite or deletion. A full store fails closed. Actual physical topology, concurrent insertion and bounded read must be tested. Reference tracking, ownership proof and recovery/backup retention must be reviewed before asset removal or persistent Glass references are enabled.

## Consequences / remaining work

This PR is an isolated adapter, not user-facing wallpaper import. No dependency, entitlement or release change. Production composition, user-selected bounded input read, validated rendering, reference lifecycle, versioned atomic settings migration, preview/cancel and orphan recovery are separate work. Do not silently persist a wallpaper reference to an uncommitted asset. No source paths or raw image data in diagnostics. Existing ADRs remain authoritative.