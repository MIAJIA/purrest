import AppKit
import AVFoundation

/// Live camera preview tile shown during a break. Just a video feed, no skeleton
/// tracking, no pose detection — that's v0.3 (MediaPipe).
///
/// The point of THIS version: dogfood "does seeing yourself during a break feel
/// good or weird?" If it feels good, MediaPipe + pose feedback is worth building.
/// If it feels intrusive or vain, kill the feature.
///
/// Requires:
///   - .app bundle (raw binaries can't show camera permission dialogs)
///   - `NSCameraUsageDescription` in Info.plist
///   - First launch triggers system permission prompt
final class SelfieView: NSView {
    private let session = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer = CALayer()
        layer?.backgroundColor = NSColor(white: 0.04, alpha: 1).cgColor
        layer?.cornerRadius = 16
        layer?.masksToBounds = true
        layer?.borderColor = NSColor(srgbRed: 0.30, green: 1.0, blue: 0.72, alpha: 0.22).cgColor
        layer?.borderWidth = 1.5
        requestAccessAndStart()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    override func layout() {
        super.layout()
        previewLayer?.frame = bounds
    }

    private func requestAccessAndStart() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            startSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted {
                        self?.startSession()
                    } else {
                        print("[Purrest] selfie: camera permission denied")
                        self?.showFallback()
                    }
                }
            }
        case .denied, .restricted:
            print("[Purrest] selfie: camera permission previously denied/restricted")
            showFallback()
        @unknown default:
            showFallback()
        }
    }

    private func startSession() {
        guard let device =
                AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
                ?? AVCaptureDevice.default(for: .video)
        else {
            print("[Purrest] selfie: no camera device available")
            showFallback()
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) { session.addInput(input) }
        } catch {
            print("[Purrest] selfie: input error \(error)")
            showFallback()
            return
        }

        session.sessionPreset = .medium

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.frame = bounds
        preview.videoGravity = .resizeAspectFill
        if let connection = preview.connection, connection.isVideoMirroringSupported {
            connection.automaticallyAdjustsVideoMirroring = false
            connection.isVideoMirrored = true  // mirror so it feels like a mirror, not a security cam
        }
        layer?.insertSublayer(preview, at: 0)
        previewLayer = preview

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.startRunning()
        }

        print("[Purrest] selfie: session started")
    }

    private func showFallback() {
        let label = NSTextField(labelWithString: "📷  Camera off")
        label.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .medium)
        label.textColor = NSColor(white: 1, alpha: 0.45)
        label.backgroundColor = .clear
        label.isBordered = false
        label.alignment = .center
        label.frame = NSRect(x: 0, y: bounds.midY - 10, width: bounds.width, height: 20)
        label.autoresizingMask = [.minXMargin, .maxXMargin, .minYMargin, .maxYMargin]
        addSubview(label)
    }

    func stop() {
        if session.isRunning {
            session.stopRunning()
        }
    }

    deinit {
        stop()
    }
}
