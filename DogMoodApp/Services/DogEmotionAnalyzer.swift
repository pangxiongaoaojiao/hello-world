import AVFoundation
import Foundation

protocol DogEmotionAnalyzing {
    func analyze(sampleBuffer: CMSampleBuffer) async -> EmotionPrediction?
}

/// MVP 阶段的占位实现：
/// - 随机返回一个情绪
/// - 后续可替换为 Vision + CoreML 推理
final class MockDogEmotionAnalyzer: DogEmotionAnalyzing {
    func analyze(sampleBuffer: CMSampleBuffer) async -> EmotionPrediction? {
        guard CMSampleBufferIsValid(sampleBuffer) else { return nil }

        let emotion = DogEmotion.allCases.randomElement() ?? .relaxed
        let confidence = Double.random(in: 0.55...0.95)
        return EmotionPrediction(emotion: emotion, confidence: confidence, timestamp: Date())
    }
}
