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

        // Cat image (center)
        let catSize: CGFloat = min(width, height) * 0.35
        if let catImage = AssetRotator.shared.next() {
            let imageView = NSImageView(image: catImage)
            imageView.imageScaling = .scaleProportionallyUpOrDown
            imageView.frame = NSRect(
                x: (width - catSize) / 2,
                y: (height - catSize) / 2 + 80,
                width: catSize,
                height: catSize
            )
            addSubview(imageView)
        }

        // Instruction text
        let instruction = NSTextField(labelWithString: "Look at the sky for 2 minutes 🌤\n看 2 分钟窗外")
        instruction.font = .systemFont(ofSize: 36, weight: .semibold)
        instruction.textColor = NSColor.white
        instruction.alignment = .center
        instruction.backgroundColor = .clear
        instruction.isBordered = false
        instruction.maximumNumberOfLines = 2
        instruction.usesSingleLineMode = false
        instruction.lineBreakMode = .byWordWrapping
        instruction.frame = NSRect(
            x: 0,
            y: (height - catSize) / 2 - 100,
            width: width,
            height: 120
        )
        addSubview(instruction)

        // Countdown
        let countdown = NSTextField(labelWithString: formatTime(totalDuration))
        countdown.font = .monospacedSystemFont(ofSize: 56, weight: .ultraLight)
        countdown.textColor = NSColor.white.withAlphaComponent(0.6)
        countdown.alignment = .center
        countdown.backgroundColor = .clear
        countdown.isBordered = false
        countdown.frame = NSRect(
            x: 0,
            y: (height - catSize) / 2 - 200,
            width: width,
            height: 80
        )
        addSubview(countdown)
        countdownLabel = countdown

        // Snooze button (visible only for first 5 sec)
        let snooze = NSButton(title: "Finish my thought (1 min)", target: self, action: #selector(snoozeTapped))
        snooze.bezelStyle = .rounded
        snooze.font = .systemFont(ofSize: 14)
        snooze.sizeToFit()
        var snoozeFrame = snooze.frame
        snoozeFrame.origin = NSPoint(x: (width - snoozeFrame.width) / 2, y: 60)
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
