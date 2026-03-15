import AVFoundation
import Foundation

@MainActor
final class EmotionViewModel: ObservableObject {
    @Published var currentPrediction: EmotionPrediction?
    @Published var recentPredictions: [EmotionPrediction] = []
    @Published var isRunning = false
    @Published var permissionDenied = false

    private let cameraManager: CameraManager
    private let analyzer: DogEmotionAnalyzing
    private var isAnalyzingFrame = false

    init(cameraManager: CameraManager = .init(), analyzer: DogEmotionAnalyzing = MockDogEmotionAnalyzer()) {
        self.cameraManager = cameraManager
        self.analyzer = analyzer

        cameraManager.onFrame = { [weak self] buffer in
            guard let self else { return }
            Task { await self.handleFrame(buffer) }
        }
    }

    func setup() async {
        let granted = await cameraManager.requestPermission()
        guard granted else {
            permissionDenied = true
            return
        }

        do {
            try cameraManager.configureSession()
        } catch {
            permissionDenied = true
        }
    }

    func start() {
        cameraManager.start()
        isRunning = true
    }

    func stop() {
        cameraManager.stop()
        isRunning = false
    }

    private func handleFrame(_ buffer: CMSampleBuffer) async {
        guard !isAnalyzingFrame else { return }
        isAnalyzingFrame = true
        defer { isAnalyzingFrame = false }

        guard let prediction = await analyzer.analyze(sampleBuffer: buffer) else { return }
        currentPrediction = prediction
        recentPredictions.insert(prediction, at: 0)

        if recentPredictions.count > 10 {
            recentPredictions.removeLast(recentPredictions.count - 10)
        }
    }
}
