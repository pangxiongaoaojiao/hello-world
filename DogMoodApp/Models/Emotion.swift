import Foundation

enum DogEmotion: String, CaseIterable, Identifiable {
    case happy = "开心"
    case bored = "无聊"
    case depressed = "郁闷"
    case anxious = "紧张"
    case relaxed = "放松"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .happy: return "😄"
        case .bored: return "🥱"
        case .depressed: return "😞"
        case .anxious: return "😰"
        case .relaxed: return "😌"
        }
    }
}

struct EmotionPrediction: Identifiable {
    let id = UUID()
    let emotion: DogEmotion
    let confidence: Double
    let timestamp: Date
}
