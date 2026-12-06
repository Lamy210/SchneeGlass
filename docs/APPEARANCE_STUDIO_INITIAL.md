# Appearance Studio — initial native editor

Stacked on #655. The Window Options menu offers an Appearance Studio with live material/gradient and four existing opacity presets. Preview is transient in the existing hosting view, and Save persists the two existing preferences; Cancel restores the committed values. Before saving, recheck the Glass identity, authoritative configuration, idle state and original preferences. A stale/deleted target is not written. AppKit and the separate UserDefaults keys do not provide an atomic multi-setting commit. No image assets are stored or imported in this slice.

Three adaptive light/dark gradient wallpapers are included (Aurora, Midnight, Rose), plus the four native materials. Reduce Transparency retains the existing fallback. Image wallpaper import requires bounded read/decode, owned asset topology, crash/backup recovery, reference lifecycle and a separately reviewed ADR. No arbitrary filesystem write or permission expansion.

Native QA still required: picker layout, keyboard/VoiceOver, minimum window, cancel and focus, live copy/reconnect and concurrent change, real light/dark contrast, restart, and default visual regression. No synthetic images are automatically accepted as new baselines.
