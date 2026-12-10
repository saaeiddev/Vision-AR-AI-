Warning: truncated output (original token count: 1170)
Total output lines: 131

import ARKit
import AVFoundation
import Combine
import UIKit
import Vision

enum CameraFailure {
    case permissionDenied
    case worldTrackingUnavailable
    case session
}

final class CameraScanner: NSObject, ObservableObject {
    private var session: ARSession?

    @Published private(set) var failure: CameraFailure?
    @Published private(set) var isReady = false
    @Published private(set) var recognizedLabel = ""
    @Published private(set) var confidence: Double = 0

    private let frameQueue = DispatchQueue(label: "ai.visionar.camera.vision", qos: .userInitiated)
    private let inferenceQueue = DispatchQueue(label: "ai.visionar.classification", qos: .userInitiated)
    private var lastVisionRun = Date.distantPast
    private var isStarting = false
    private var startupTask: Task<Void, Never>?
    private var configuration: ARWorldTrackingConfiguration {
        let configuration = ARWorldTrackingConfiguration()
        configuration.worldAlignment = .gravity
        configuration.planeDetection = [.horizontal, .vertical]
        configuration.isLightEstimationEnabled = true
        return configuration
    }

    @MainActor func attach(session: ARSession) {
        guard self.session !== session else { return }
        self.session = session
        session.delegate = self
        session.delegateQueue = frameQueue
    }

    @MainActor func start() {
        guard let session, !isReady, !isStarting else { return }
        isStarting = true
        startupTask = Task { [weak self] in
            guard let self else { return }
            defer {
                self.isStarting = false
                self.startupTask = nil
            }
            let permission = AVCaptureDevice.authorizationStatus(for: .video)
            let allowed: Bool
            if permission == .authorized {
                allowed = true
            } else if permission == .notDetermined {
                allowed = await withCheckedContinuation { continuation in
          …170 tokens truncated…{
                self.isReady = true
                self.failure = nil
            }
        }
    }

    @MainActor func stop() {
        startupTask?.cancel()
        startupTask = nil
        isStarting = false
        session?.pause()
        isReady = false
    }

    private func classify(_ pixelBuffer: CVPixelBuffer) {
        let classification = VNClassifyImageRequest()
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right)
        do {
            try handler.perform([classification])
            let best = classification.results?.first
            DispatchQueue.main.async {
                guard let best, best.confidence >= 0.16 else {
                    self.recognizedLabel = ""
                    self.confidence = 0
                    return
                }
                self.recognizedLabel = best.identifier.replacingOccurrences(of: "_", with: " ")
                self.confidence = Double(best.confidence)
            }
        } catch {
            // A failed local frame request must not interrupt the AR session.
        }
    }
}

extension CameraScanner: ARSessionDelegate {
    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        let pixelBuffer = frame.capturedImage
        let now = Date()
        guard now.timeIntervalSince(lastVisionRun) >= 1.4 else { return }
        lastVisionRun = now
        inferenceQueue.async { [weak self] in self?.classify(pixelBuffer) }
    }

    func session(_ session: ARSession, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.failure = .session
            self.isReady = false
        }
    }

    func sessionWasInterrupted(_ session: ARSession) {
        DispatchQueue.main.async { self.isReady = false }
    }

    func sessionInterruptionEnded(_ session: ARSession) {
        session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        DispatchQueue.main.async { self.isReady = true }
    }
}
