import AppKit

/// Cinema + Card layout (v0.2 redesign):
///   - Atmospheric backdrop fills the entire window (no transparent dim).
///   - A white-cream card holds the rotating asset (gif / png), centered, ~62% of min dim.
///   - Title sits above the card, countdown below, skip hint at the very bottom.
///   - Click anywhere dismisses (the only load-bearing escape path for v0.1).
///
/// Selfie / MediaPipe pose detection is the v0.3 feature — not in this version.
/// When it lands, the layout splits into two equal cards (target + you) per
/// playground design "side-by-side" mode.
final class BreakView: NSView {
    private let isPrimary: Bool
    private let totalDuration: TimeInterval
    private let snoozeHandler: (String) -> Void
    private let startTime = Date()

    private var backdropView: BackdropView?
    private var cardShadowView: NSView?
    private var cardContentView: NSView?
    private var imageView: NSImageView?
    private var titleLabel: NSTextField?
    private var countdownLabel: NSTextField?
    private var hintLabel: NSTextField?
    private var selfieView: SelfieView?
    private var countdownTimer: Timer?

    init(frame: NSRect, isPrimary: Bool, duration: TimeInterval, snoozeHandler: @escaping (String) -> Void) {
        self.isPrimary = isPrimary
        self.totalDuration = duration
        self.snoozeHandler = snoozeHandler
        super.init(frame: frame)
        wantsLayer = true
        layer = CALayer()
        layer?.backgroundColor = NSColor.clear.cgColor  // transparent — desktop peeks through during backdrop's breath

        buildBackdrop()
        if isPrimary {
            buildPrimaryUI()
            countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                self?.tick()
            }
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    override func layout() {
        super.layout()
        layoutSubviews()
    }

    // MARK: - Build

    private func buildBackdrop() {
        let backdrop = BackdropView(frame: bounds)
        backdrop.autoresizingMask = [.width, .height]
        addSubview(backdrop)
        backdropView = backdrop
    }

    private func buildPrimaryUI() {
        // --- Card (asset container) ------------------------------------------
        // Outer shadow view (no clipping)
        let shadowView = NSView()
        shadowView.wantsLayer = true
        shadowView.layer = CALayer()
        shadowView.layer?.shadowColor = NSColor.black.cgColor
        shadowView.layer?.shadowOpacity = 0.55
        shadowView.layer?.shadowOffset = CGSize(width: 0, height: -10)
        shadowView.layer?.shadowRadius = 36
        shadowView.layer?.masksToBounds = false
        addSubview(shadowView)
        cardShadowView = shadowView

        // Inner card (clipping + bg + rounded corners)
        let card = NSView()
        card.wantsLayer = true
        card.layer = CALayer()
        card.layer?.backgroundColor = NSColor(srgbRed: 0.984, green: 0.969, blue: 0.937, alpha: 1).cgColor
        card.layer?.cornerRadius = 22
        card.layer?.masksToBounds = true
        shadowView.addSubview(card)
        cardContentView = card

        // Image inside card
        let iv = NSImageView()
        iv.imageScaling = .scaleProportionallyUpOrDown
        iv.animates = true
        iv.isEditable = false
        (iv.cell as? NSImageCell)?.isBordered = false
        if let asset = AssetRotator.shared.next() {
            iv.image = asset
        }
        card.addSubview(iv)
        imageView = iv

        // --- Title (top) -----------------------------------------------------
        let title = makeLabel(
            text: "Look at the sky for 2 minutes 🌤  ·  看 2 分钟窗外",
            font: NSFont.systemFont(ofSize: 22, weight: .light).italicized(),
            color: NSColor(white: 1, alpha: 0.92)
        )
        title.alignment = .center
        addSubview(title)
        titleLabel = title

        // --- Countdown (below card) -----------------------------------------
        let cd = makeLabel(
            text: formatTime(totalDuration),
            font: NSFont.monospacedDigitSystemFont(ofSize: 44, weight: .ultraLight),
            color: NSColor(white: 1, alpha: 0.8)
        )
        cd.alignment = .center
        addSubview(cd)
        countdownLabel = cd

        // --- Skip hint (very bottom) ----------------------------------------
        let hint = makeLabel(
            text: "CLICK ANYWHERE TO SKIP",
            font: NSFont.monospacedSystemFont(ofSize: 10, weight: .medium),
            color: NSColor(white: 1, alpha: 0.42)
        )
        hint.alignment = .center
        // letter-spaced via attributed string
        hint.attributedStringValue = NSAttributedString(
            string: "CLICK ANYWHERE TO SKIP",
            attributes: [
                .font: NSFont.monospacedSystemFont(ofSize: 10, weight: .medium),
                .foregroundColor: NSColor(white: 1, alpha: 0.42),
                .kern: 2.0,
            ]
        )
        addSubview(hint)
        hintLabel = hint

        // --- Selfie (PiP, bottom-right) -------------------------------------
        // Opt-in via env var for now. v0.3 will move it to a menu-bar toggle.
        if ProcessInfo.processInfo.environment["PURREST_SELFIE"] == "1" {
            let selfie = SelfieView(frame: .zero)
            addSubview(selfie)
            selfieView = selfie
        }
    }

    private func makeLabel(text: String, font: NSFont, color: NSColor) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = font
        label.textColor = color
        label.backgroundColor = .clear
        label.isBordered = false
        label.isEditable = false
        label.isSelectable = false
        label.maximumNumberOfLines = 1
        return label
    }

    // MARK: - Layout

    private func layoutSubviews() {
        let width = bounds.width
        let height = bounds.height
        let minDim = min(width, height)
        let cardSize = minDim * 0.62

        // Card centered, slightly above geometric center to leave room for countdown below
        let cardY = (height - cardSize) / 2 + height * 0.02
        let cardX = (width - cardSize) / 2
        let cardFrame = NSRect(x: cardX, y: cardY, width: cardSize, height: cardSize)

        cardShadowView?.frame = cardFrame
        cardContentView?.frame = NSRect(origin: .zero, size: cardFrame.size)

        // Image padded inside card (~88%)
        let imagePadding = cardSize * 0.06
        imageView?.frame = NSRect(
            x: imagePadding,
            y: imagePadding,
            width: cardSize - imagePadding * 2,
            height: cardSize - imagePadding * 2
        )

        // Title above card
        let titleHeight: CGFloat = 32
        let titleGap: CGFloat = 28
        titleLabel?.frame = NSRect(
            x: 0,
            y: cardY + cardSize + titleGap,
            width: width,
            height: titleHeight
        )

        // Countdown below card
        let cdHeight: CGFloat = 60
        let cdGap: CGFloat = 20
        countdownLabel?.frame = NSRect(
            x: 0,
            y: cardY - cdGap - cdHeight,
            width: width,
            height: cdHeight
        )

        // Hint very bottom
        hintLabel?.frame = NSRect(
            x: 0,
            y: height * 0.04,
            width: width,
            height: 16
        )

        // Selfie PiP bottom-right (~22% of min dim, 4:5)
        if let selfie = selfieView {
            let selfieW = minDim * 0.22
            let selfieH = selfieW * 5 / 4
            let pad = minDim * 0.04
            selfie.frame = NSRect(
                x: width - selfieW - pad,
                y: pad,
                width: selfieW,
                height: selfieH
            )
        }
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

    // MARK: - Mouse / keyboard

    override var acceptsFirstResponder: Bool { true }

    override func mouseDown(with event: NSEvent) {
        print("[debug] BreakView.mouseDown → skip via click")
        selfieView?.stop()
        snoozeHandler("click")
    }

    // ESC / ⌘. / ⌘, kept as latent escape hatches — work once Purrest is built
    // as a proper .app bundle (v0.1.x) and key-window focus routes correctly.
    private func isSkipShortcut(_ event: NSEvent) -> Bool {
        if event.keyCode == 53 { return true }  // ESC
        if event.modifierFlags.contains(.command) {
            let chars = event.charactersIgnoringModifiers ?? ""
            if chars == "." || chars == "," { return true }
            if event.keyCode == 47 || event.keyCode == 43 { return true }
        }
        return false
    }

    override func keyDown(with event: NSEvent) {
        if isSkipShortcut(event) {
            snoozeHandler("shortcut")
            return
        }
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if isSkipShortcut(event) {
            snoozeHandler("shortcut")
            return true
        }
        return true
    }
}

// MARK: - Font helper

private extension NSFont {
    /// Returns an italicized version of this font, falling back to the same font if italic traits unavailable.
    func italicized() -> NSFont {
        let italicDescriptor = fontDescriptor.withSymbolicTraits(.italic)
        return NSFont(descriptor: italicDescriptor, size: pointSize) ?? self
    }
}
