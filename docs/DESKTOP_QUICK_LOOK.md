# Desktop file Quick Look

First slice: focused regular file Space/context menu opens a native QLPreviewView sheet while the existing connected Glass is ready and idle. Only displayed, current direct regular children are eligible, no known links/packages/directories. Selection/filter/source/generation/busy changes dismiss or remove the preview. Close the Quick Look view on teardown. Return/double-click and nonpreviewable file keyboard open remain unchanged.

This is an explicit OS preview handoff, not a pinned-descriptor read or an authorization API. Files can change between snapshot and handoff; Sandbox remains authoritative, Quick Look may render unavailable content, and the preview is never evidence for later file operations. Native rendering/accessibility, sheet dismissal, source disconnection and resource lifecycle on macOS 15/26 require QA. Thumbnail caching and outbound drag are separate, because they need additional resource and authority validation. No new dependencies or permissions.

Apple API: https://developer.apple.com/documentation/quicklookui/qlpreviewview