import Cocoa
import FinderSync

/// Finder Sync extension whose only job is adding "Copy Full Path" to the
/// top level of Finder's context menu (Quick Actions can't go there).
final class FinderSync: FIFinderSync {
    override init() {
        super.init()
        // Finder only calls menu(for:) inside watched dirs, so watch the root
        // plus every mounted volume (external disks, network shares).
        let vols = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: nil) ?? []
        FIFinderSyncController.default().directoryURLs = Set([URL(fileURLWithPath: "/")] + vols)
    }

    override func menu(for kind: FIMenuKind) -> NSMenu? {
        // Items = right-click on a selection; Container = right-click on empty space.
        guard kind == .contextualMenuForItems || kind == .contextualMenuForContainer else { return nil }
        let menu = NSMenu()
        let item = menu.addItem(withTitle: "Copy Full Path", action: #selector(copyPath(_:)), keyEquivalent: "")
        // Finder copies the menu into its own process and drops the template flag,
        // so the symbol arrives black. Bake in the menu text color for the current
        // appearance instead; menu(for:) runs per right-click, so theme switches apply.
        let dark = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        let tint = (dark ? NSColor.white : NSColor.black).withAlphaComponent(0.85)
        let cfg = NSImage.SymbolConfiguration(pointSize: 13, weight: .regular)
            .applying(NSImage.SymbolConfiguration(paletteColors: [tint]))
        if let img = NSImage(systemSymbolName: "document.on.clipboard", accessibilityDescription: "Copy Full Path")?
            .withSymbolConfiguration(cfg) {
            img.size = NSSize(width: 16, height: 16)
            item.image = img
        }
        return menu
    }

    @objc func copyPath(_ sender: AnyObject?) {
        let c = FIFinderSyncController.default()
        // Selection wins; with nothing selected fall back to the folder clicked in.
        var urls = c.selectedItemURLs() ?? []
        if urls.isEmpty, let t = c.targetedURL() { urls = [t] }
        guard !urls.isEmpty else { return }
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(urls.map(\.path).joined(separator: "\n"), forType: .string)
    }
}
