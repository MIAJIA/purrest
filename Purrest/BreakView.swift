import AppKit

/// Renders the break screen: cat image (primary monitor only) + bilingual instruction + countdown + 5-sec-only snooze.
/// Secondary monitors get a dimmed background only.
final class BreakView: NSView {
    private let isPrimary: Bool
    private let totalDuration: TimeInterval
    private let snoozeHandler: () -> Void
    private let startTime = Date()

    private var countdownLabel: NSTextField?
    private var snoozeButton: NSButton?
    private var countdownTimer: Timer?

    init(frame: NSRect, isPrimary: Bool, duration: TimeInterval, snoozeHandler: @escaping () -> Void) {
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

        // Snooze button — bottom (visible only first 5 sec)
        let snooze = NSButton(title: "Finish my thought (1 min)", target: self, action: #selector(snoozeTapped))
        snooze.bezelStyle = .rounded
        snooze.font = .systemFont(ofSize: 13)
        snooze.sizeToFit()
        var snoozeFrame = snooze.frame
        snoozeFrame.origin = NSPoint(x: (width - snoozeFrame.width) / 2, y: 40)
        snooze.frame = snoozeFrame
        addSubview(snooze)
        snoozeButton = snooze
    }

    @objc private func snoozeTapped() {
        snoozeHandler()
    }

    // MARK: - Tick

    private func tick() {
        let elapsed = Date().timeIntervalSince(startTime)
        let remaining = max(0, totalDuration - elapsed)
        countdownLabel?.stringValue = formatTime(remaining)

        // Hide snooze after 5 sec
        if elapsed > 5, snoozeButton?.isHidden == false {
            snoozeButton?.isHidden = true
        }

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
        // Swallow cmd-Q, cmd-W, cmd-Tab if possible (cmd-Tab is OS-level, can't fully block).
        return true
    }
}
