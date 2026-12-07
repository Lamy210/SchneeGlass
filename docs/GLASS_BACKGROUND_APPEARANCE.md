# Glass background appearance — initial implementation

Related: #653 AP01/AP02. Per-Glass Window Options offers standard, light, dense native frosted material and solid background. The existing 70/80/90/100% preference is now applied only to the background; old numeric settings remain readable, but visual behavior intentionally changes (content and window controls are not dimmed). Default remains standard material, 100%. Existing windows/hosting views are updated in place. Reduce Transparency uses an opaque system background regardless of the preset.

New material values use the existing window preference adapter and are removed with the Glass, including retention reconciliation. Unknown values fall back to standard. No folder configuration schema, entitlements, dependencies or release contracts change.

Manual QA on macOS 15/26: each material/opacity, copy/recovery control legibility, live update, unchanged frame/session, restart/individual settings, light/dark, Reduce Transparency, minimum-size panel, Japanese/English menus. Native blur is OS-controlled. Wallpaper import, full Appearance Studio, themes, continuous sliders and transactional preview/cancel remain follow-up scope. Do not infer native visual quality from unit tests alone.
