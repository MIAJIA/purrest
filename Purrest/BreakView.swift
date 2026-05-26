import AppKit

/// Renders the break screen: cat image (primary monitor only) + bilingual instruction + countdown + 5-sec-only snooze.
/// Secondary monitors get a dimmed background only.
final class BreakView: NSView {
    private let isPrimary: Bool
    private let totalDuration: TimeInterval
    private let snoozeHandler: (String) -> Void  // reason: "button" | "shortcut"
    private let startTime = Date()

    private var countdownLabel: NSTextField?
    private var snoozeButton: NSButton?
    private var countdownTimer: Timer?

    init(frame: NSRect, isPrimary: Bool, duration: TimeInterval, snoozeHandler: @escaping (String) -> Void) {
        self.isPrimary = isPrimary
        self.totalDuration = duration
        self.snoozeHandler = snoozeHandler
        super.init(frame: frame)

        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor

        if isPrimary {
            buildPrimaryUI()
            countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                self?.tick()
            }
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    // MARK: - UI

    private func buildPrimaryUI() {
        let width = bounds.width
        let height = bounds.height
        let catSize = min(width, height) * 0.8  // 大猫 — 占屏 80%

        // Cat — center-dominant
        if let catImage = AssetRotator.shared.next() {
            let imageView = NSImageView(image: catImage)
            imageView.imageScaling = .scaleProportionallyUpOrDown
            imageView.animates = true  // 启用 GIF 动画
            imageView.frame = NSRect(
                x: (width - catSize) / 2,
                y: (height - catSize) / 2,
                width: catSize,
                height: catSize
            )
            addSubview(imageView)
        }

        // Instruction — top strip (above the cat)
        let instruction = NSTextField(labelWithString: "Look at the sky for 2 minutes 🌤  ·  看 2 分钟窗外")
        instruction.font = .systemFont(ofSize: 22, weight: .semibold)
        instruction.textColor = NSColor.white
        instruction.alignment = .center
        instruction.backgroundColor = .clear
        instruction.isBordered = false
        instruction.maximumNumberOfLines = 1
        instruction.frame = NSRect(x: 0, y: height - 70, width: width, height: 40)
        addSubview(instruction)

        // Countdown — bottom strip (below the cat)
        let countdown = NSTextField(labelWithString: formatTime(totalDuration))
        countdown.font = .monospacedSystemFont(ofSize: 30, weight: .ultraLight)
        countdown.textColor = NSColor.white.withAlphaComponent(0.75)
        countdown.alignment = .center
        countdown.backgroundColor = .clear
        countdown.isBordered = false
        countdown.frame = NSRect(x: 0, y: 90, width: width, height: 44)
        addSubview(countdown)
        countdownLabel = countdown

        // Skip button — always visible (meeting escape hatch)
        let skip = NSButton(title: "Skip break  ⌘.", target: self, action: #selector(snoozeTapped))
        skip.bezelStyle = .rounded
        skip.font = .systemFont(ofSize: 13)
        skip.sizeToFit()
        var skipFrame = skip.frame
        skipFrame.origin = NSPoint(x: (width - skipFrame.width) / 2, y: 40)
        skip.frame = skipFrame
        addSubview(skip)
        snoozeButton = skip
    }

    @objc private func snoozeTapped() {
        snoozeHandler("button")
    }

    // MARK: - Tick

    private func tick() {
        let elapsed = Date().timeIntervalSince(startTime)
        let remaining = max(0, totalDuration - elapsed)
        countdownLabel?.stringValue = formatTime(remaining)

        if remaining <= 0 {
            countdownTimer?.invalidate()
        }
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let s = Int(seconds.rounded(.down))
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    // MARK: - Event handling

    override var acceptsFirstResponder: Bool { true }

    override func keyDown(with event: NSEvent) {
        // Swallow all keyboard events. v0.2 may allow ESC after the forced 90% window.
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        // ⌘. = emergency skip (meeting escape hatch)
        if event.modifierFlags.contains(.command), event.charactersIgnoringModifiers == "." {
            snoozeHandler("shortcut")
            return true
        }
        // Swallow all other key equivalents (cmd-Q, cmd-W, etc.)
        return true
    }
}
