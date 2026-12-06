import AppKit
import FileDomain
import Foundation
import QuickLookUI
import SwiftUI

/// Eligibility only, not a filesystem identity proof or a security-scope grant.
enum DesktopQuickLookPolicy {
  static func allows(_ item: GlassItem, in snapshot: FolderSnapshot) -> Bool {
    item.kind == .regular && item.url.isFileURL
      && item.url.standardizedFileURL.deletingLastPathComponent()
        == snapshot.folderIdentity.standardizedURL
      && snapshot.items.contains(item)
  }
}

/// Explicit read-only preview while the owning Glass remains connected.
/// Quick Look owns the rendering; this view performs no file mutation.
struct DesktopQuickLookView: NSViewRepresentable {
  let url: URL

  func makeNSView(context: Context) -> NSView {
    guard let view = QLPreviewView(frame: .zero, style: .normal) else {
      return NSView()
    }
    view.shouldCloseWithWindow = false
    view.autostarts = true
    view.previewItem = url as NSURL
    return view
  }

  func updateNSView(_ nsView: NSView, context: Context) {}

  static func dismantleNSView(_ nsView: NSView, coordinator: ()) {
    (nsView as? QLPreviewView)?.close()
  }
}
