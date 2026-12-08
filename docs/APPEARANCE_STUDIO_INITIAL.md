# Appearance Studio — initial native editor

Stacked on #655. The Window Options menu offers an Appearance Studio with live material/gradient and four existing opacity presets. Preview is transient in the existing hosting view, and Save persists the two existing preferences; Cancel restores the committed values. Before saving, recheck the Glass identity, authoritative configuration, idle state and original preferences. A stale/deleted target is not written. AppKit and the separate UserDefaults keys do not provide an atomic multi-setting commit. No image assets are stored or imported in this slice.

Three adaptive light/dark gradient wallpapers are included (Aurora, Midnight, Rose), plus the four native materials. Reduce Transparency retains the existing fallback. Image wallpaper import requires bounded read/decode, owned asset topology, crash/backup recovery, reference lifecycle and a separately reviewed ADR. No arbitrary filesystem write or permission expansion.

Native QA still required: picker layout, keyboard/VoiceOver, minimum window, cancel and focus, live copy/reconnect and concurrent change, real light/dark contrast, restart, and default visual regression. No synthetic images are automatically accepted as new baselines.

## Wallpaper-preserving appearance changes

When the final material is unchanged, preview keeps the current wallpaper and Save changes only the selected opacity (or nothing). A different final material previews and replaces the wallpaper; explicit Clear Wallpaper remains available. Cancel preserves the committed selection. Before Save, reject a stale asset reference or changed in-memory image as well as the existing identity/material/opacity/busy checks. Stored assets are never deleted by this change. The existing non-atomic UserDefaults/asset-store contract remains. Native QA: saved and session-only wallpaper, opacity-only Save, no-op Save, changing material then returning to original, Cancel, restart and stale restoration/import conflict. Automated preference tests do not establish native modal/preview behavior.
