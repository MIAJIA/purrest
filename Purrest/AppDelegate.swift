import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var scheduler: Scheduler!

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
        scheduler = Scheduler()
        // PURREST_TEST_BREAK=1 → 30s interval + 15s duration + first break in 3s. Dev only.
        if ProcessInfo.processInfo.environment["PURREST_TEST_BREAK"] != nil {
            scheduler.durationSeconds = 15
            scheduler.intervalSeconds = 30
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
                self?.scheduler.triggerNow()
            }
        } else {
            scheduler.start()
        }
        updateStatusTitle()

        // Refresh menu countdown every 15s
        Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            self?.updateStatusTitle()
        }
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.title = "🐈"
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Take a break now", action: #selector(triggerBreakNow), keyEquivalent: "b"))
        menu.addItem(NSMenuItem(title: "Skip next break", action: #selector(skipNext), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Reveal cat folder in Finder", action: #selector(revealCatFolder), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "Preferences…", action: #selector(openPrefs), keyEquivalent: ","))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit Purrest", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        for item in menu.items {
            item.target = self
        }
        statusItem.menu = menu
    }

    private func updateStatusTitle() {
        guard let next = scheduler?.nextBreakDate else { return }
        let remaining = max(0, next.timeIntervalSinceNow)
        let m = Int(remaining) / 60
        statusItem.button?.title = "🐈 \(m)m"
    }

    @objc private func triggerBreakNow() {
        scheduler.triggerNow()
    }

    @objc private func skipNext() {
        scheduler.skipNext()
        updateStatusTitle()
    }

    @objc private func revealCatFolder() {
        let url = AssetRotator.userCatDirectory()
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        NSWorkspace.shared.open(url)
    }

    @objc private func openPrefs() {
        // TODO v0.2: preferences window
        let alert = NSAlert()
        alert.messageText = "Preferences"
        alert.informativeText = "Preferences UI is coming in v0.2. For now, defaults: 60-min interval, 2-min duration, snooze allowed."
        alert.runModal()
    }
}
