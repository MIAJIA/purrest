import AppKit

/// Rotating cat library. Pulls from bundled `Purrest/Cats/` resources + user-provided
/// `~/Library/Application Support/Purrest/cats/`. Random pick without repeats until
/// the library is exhausted, then reshuffle. This matters: single-image break popups
/// habituate within weeks (HabitLab CSCW'18 — rotating interventions are +34% more
/// effective than static ones).
final class AssetRotator {
    static let shared = AssetRotator()

    private var queue: [NSImage] = []
    private var lastReloadDate: Date = .distantPast
    private let reloadInterval: TimeInterval = 60 * 10  // reload every 10 min to pick up user additions

    func next() -> NSImage? {
        if queue.isEmpty || Date().timeIntervalSince(lastReloadDate) > reloadInterval {
            reload()
        }
        return queue.popLast()
    }

    private func reload() {
        var imgs = loadBundled() + loadUserAdded()
        if imgs.isEmpty {
            imgs = [makeFallbackCat()]
        }
        queue = imgs.shuffled()
        lastReloadDate = Date()
    }

    private func loadBundled() -> [NSImage] {
        guard let urls = Bundle.main.urls(forResourcesWithExtension: nil, subdirectory: "Cats") else {
            return []
        }
        return urls.compactMap { url -> NSImage? in
            guard ["png", "jpg", "jpeg", "gif"].contains(url.pathExtension.lowercased()) else { return nil }
            return NSImage(contentsOf: url)
        }
    }

    private func loadUserAdded() -> [NSImage] {
        let dir = Self.userCatDirectory()
        guard let contents = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else {
            return []
        }
        return contents.compactMap { url -> NSImage? in
            guard ["png", "jpg", "jpeg", "gif"].contains(url.pathExtension.lowercased()) else { return nil }
            return NSImage(contentsOf: url)
        }
    }

    private func makeFallbackCat() -> NSImage {
        // If somehow nothing loaded, render a giant 🐈 so the break still happens.
        let size = NSSize(width: 512, height: 512)
        let img = NSImage(size: size)
        img.lockFocus()
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 400),
        ]
        let str = "🐈" as NSString
        let drawSize = str.size(withAttributes: attrs)
        str.draw(
            at: NSPoint(x: (size.width - drawSize.width) / 2, y: (size.height - drawSize.height) / 2),
            withAttributes: attrs
        )
        img.unlockFocus()
        return img
    }

    static func userCatDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Purrest/cats", isDirectory: true)
    }
}
