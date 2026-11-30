import Foundation
import ActivityKit

enum Mood: String, Codable, Hashable {
    case idle, thirsty, happy, sleep
    // Pixel görseller gelince Image(rawValue) ile değişecek.
    var emoji: String {
        switch self {
        case .idle: "🐥"
        case .thirsty: "🐣"
        case .happy: "🐤"
        case .sleep: "😴"
        }
    }
}

struct ChickAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var total: Int
        var goal: Int
        var mood: Mood
    }
}
