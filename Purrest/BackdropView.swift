import AppKit

/// Ambient backdrop that fills the entire break window. Six procedurally-rendered
/// "moods" rotate per break — gives every break a different atmosphere while
/// keeping the existing asset library (white-bg illustrations, narrow memes, etc.)
/// looking intentional instead of pasted on.
///
/// The card with the actual asset sits on top of this. Backdrop is the screen
/// takeover; card is the focal point.
final class BackdropView: NSView {

    enum Mood: CaseIterable {
        case dusk, sky, forest, paper, night, mist

        var label: String {
            switch self {
            case .dusk:   return "dusk"
            case .sky:    return "sky"
            case .forest: return "forest"
            case .paper:  return "paper"
            case .night:  return "night"
            case .mist:   return "mist"
            }
        }
    }

    private let mood: Mood
    private var gradientLayer: CAGradientLayer?
    private var starLayer: CALayer?

    static func defaultMood() -> Mood {
        // PURREST_BACKDROP_MOOD=paper (or any case name) forces a specific mood. Dev knob.
        if let forced = ProcessInfo.processInfo.environment["PURREST_BACKDROP_MOOD"]?.lowercased(),
           let mood = Mood.allCases.first(where: { $0.label == forced }) {
            return mood
        }
        return Mood.allCases.randomElement()!
    }

    init(frame: NSRect, mood: Mood = BackdropView.defaultMood()) {
        self.mood = mood
        super.init(frame: frame)
        wantsLayer = true
        layer = CALayer()
        layer?.backgroundColor = NSColor.black.cgColor
        buildBackdrop()
        print("[Purrest] backdrop mood=\(mood.label)")
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    override func layout() {
        super.layout()
        gradientLayer?.frame = bounds
        starLayer?.frame = bounds
    }

    private func buildBackdrop() {
        let gradient = CAGradientLayer()
        gradient.frame = bounds

        switch mood {
        case .dusk:
            gradient.colors = [
                NSColor(srgbRed: 0.18, green: 0.10, blue: 0.24, alpha: 1).cgColor,
                NSColor(srgbRed: 0.45, green: 0.20, blue: 0.22, alpha: 1).cgColor,
                NSColor(srgbRed: 0.77, green: 0.33, blue: 0.23, alpha: 1).cgColor,
            ]
            gradient.locations = [0.0, 0.55, 1.0]
            gradient.startPoint = CGPoint(x: 0.3, y: 0.0)
            gradient.endPoint   = CGPoint(x: 0.7, y: 1.0)

        case .sky:
            gradient.colors = [
                NSColor(srgbRed: 0.66, green: 0.77, blue: 0.85, alpha: 1).cgColor,
                NSColor(srgbRed: 0.86, green: 0.85, blue: 0.78, alpha: 1).cgColor,
                NSColor(srgbRed: 0.94, green: 0.90, blue: 0.80, alpha: 1).cgColor,
            ]
            gradient.locations = [0.0, 0.7, 1.0]
            gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
            gradient.endPoint   = CGPoint(x: 0.5, y: 1.0)

        case .forest:
            gradient.colors = [
                NSColor(srgbRed: 0.12, green: 0.18, blue: 0.15, alpha: 1).cgColor,
                NSColor(srgbRed: 0.27, green: 0.36, blue: 0.30, alpha: 1).cgColor,
                NSColor(srgbRed: 0.48, green: 0.55, blue: 0.43, alpha: 1).cgColor,
            ]
            gradient.locations = [0.0, 0.5, 1.0]
            gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
            gradient.endPoint   = CGPoint(x: 0.5, y: 1.0)

        case .paper:
            gradient.colors = [
                NSColor(srgbRed: 0.94, green: 0.92, blue: 0.85, alpha: 1).cgColor,
                NSColor(srgbRed: 0.90, green: 0.87, blue: 0.78, alpha: 1).cgColor,
                NSColor(srgbRed: 0.86, green: 0.82, blue: 0.72, alpha: 1).cgColor,
            ]
            gradient.locations = [0.0, 0.6, 1.0]
            gradient.startPoint = CGPoint(x: 0.2, y: 0.0)
            gradient.endPoint   = CGPoint(x: 0.8, y: 1.0)

        case .night:
            gradient.colors = [
                NSColor(srgbRed: 0.04, green: 0.06, blue: 0.13, alpha: 1).cgColor,
                NSColor(srgbRed: 0.08, green: 0.10, blue: 0.22, alpha: 1).cgColor,
                NSColor(srgbRed: 0.13, green: 0.14, blue: 0.28, alpha: 1).cgColor,
            ]
            gradient.locations = [0.0, 0.6, 1.0]
            gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
            gradient.endPoint   = CGPoint(x: 0.5, y: 1.0)
            addStarfield(to: gradient)

        case .mist:
            gradient.colors = [
                NSColor(srgbRed: 0.30, green: 0.38, blue: 0.42, alpha: 1).cgColor,
                NSColor(srgbRed: 0.51, green: 0.59, blue: 0.61, alpha: 1).cgColor,
                NSColor(srgbRed: 0.72, green: 0.77, blue: 0.77, alpha: 1).cgColor,
            ]
            gradient.locations = [0.0, 0.55, 1.0]
            gradient.startPoint = CGPoint(x: 0.5, y: 0.1)
            gradient.endPoint   = CGPoint(x: 0.5, y: 1.0)
        }

        layer?.addSublayer(gradient)
        gradientLayer = gradient

        // Subtle endpoint drift — the gradient slowly drifts over 90s.
        let drift = CABasicAnimation(keyPath: "endPoint")
        drift.fromValue = NSValue(point: NSPoint(x: gradient.endPoint.x - 0.08, y: gradient.endPoint.y))
        drift.toValue   = NSValue(point: NSPoint(x: gradient.endPoint.x + 0.08, y: gradient.endPoint.y))
        drift.duration = 90
        drift.autoreverses = true
        drift.repeatCount = .infinity
        drift.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        gradient.add(drift, forKey: "drift")

        // Long-breath opacity oscillation — 4s in, 4s out. Backdrop fades slightly
        // every cycle so the real desktop peeks through, creating visual depth.
        // (The card always stays opaque, so the focal point doesn't waver.)
        let breath = CABasicAnimation(keyPath: "opacity")
        breath.fromValue = 1.0
        breath.toValue = 0.72
        breath.duration = 4.0
        breath.autoreverses = true
        breath.repeatCount = .infinity
        breath.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        gradient.add(breath, forKey: "breath")
    }

    private func addStarfield(to host: CALayer) {
        let stars = CALayer()
        stars.frame = bounds
        host.superlayer?.addSublayer(stars)

        for _ in 0..<48 {
            let dot = CALayer()
            let size = CGFloat.random(in: 0.8...1.8)
            let x = CGFloat.random(in: 0...bounds.width)
            let y = CGFloat.random(in: bounds.height * 0.05...bounds.height * 0.65)
            dot.frame = CGRect(x: x, y: y, width: size, height: size)
            dot.cornerRadius = size / 2
            dot.backgroundColor = NSColor(white: 1, alpha: CGFloat.random(in: 0.3...0.85)).cgColor

            // Subtle twinkle
            let twinkle = CABasicAnimation(keyPath: "opacity")
            twinkle.fromValue = CGFloat.random(in: 0.2...0.5)
            twinkle.toValue = CGFloat.random(in: 0.7...1.0)
            twinkle.duration = Double.random(in: 1.5...3.5)
            twinkle.autoreverses = true
            twinkle.repeatCount = .infinity
            twinkle.beginTime = CACurrentMediaTime() + Double.random(in: 0...2)
            dot.add(twinkle, forKey: "twinkle")

            stars.addSublayer(dot)
        }
        starLayer = stars
    }
}
