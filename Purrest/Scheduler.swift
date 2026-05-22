import AppKit

final class Scheduler {
    // Configurable in v0.2 via Preferences
    var intervalSeconds: TimeInterval = 60 * 60     // 60 minutes
    var durationSeconds: TimeInterval = 120         // 2 minutes
    var idleThresholdSeconds: TimeInterval = 5 * 60 // skip if idle > 5 min

    private(set) var nextBreakDate: Date?
    private var timer: Timer?
    private var windowController: BreakWindowController?
    private var skipNextFlag = false

    func start() {
        scheduleNext()
    }

    func scheduleNext() {
        timer?.invalidate()
        let fireDate = Date().addingTimeInterval(intervalSeconds)
        nextBreakDate = fireDate
        timer = Timer.scheduledTimer(withTimeInterval: intervalSeconds, repeats: false) { [weak self] _ in
            self?.fire()
        }
    }

    func skipNext() {
        skipNextFlag = true
    }

    func triggerNow() {
        guard windowController == nil else { return }
        timer?.invalidate()
        nextBreakDate = nil

        let wc = BreakWindowController()
        windowController = wc
        wc.show(duration: durationSeconds) { [weak self] in
            self?.windowController = nil
            self?.scheduleNext()
        }
    }

    private func fire() {
        if skipNextFlag {
            skipNextFlag = false
            scheduleNext()
            return
        }

        // v0.1: simple idle check. v0.2 will add meeting detection.
        if userIdleSeconds() > idleThresholdSeconds {
            // User is already away — no break needed
            scheduleNext()
            return
        }

        triggerNow()
    }

    private func userIdleSeconds() -> TimeInterval {
        // Returns seconds since last user input (mouse/keyboard)
        let source = CGEventSource(stateID: .combinedSessionState)
        return CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: CGEventType(rawValue: ~0)!)
    }
}
