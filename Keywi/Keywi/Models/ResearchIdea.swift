import Foundation
import SwiftData

enum IdeaSource: String, Codable, CaseIterable {
    case related, questions, trends, competitor, ai

    var icon: String {
        switch self {
        case .related: return "link"
        case .questions: return "questionmark.circle"
        case .trends: return "chart.line.uptrend.xyaxis"
        case .competitor: return "person.2"
        case .ai: return "sparkles"
        }
    }
}

@Model
final class ResearchIdea {
    var id: UUID
    var term: String
    var searchVolume: Int
    var difficulty: Double
    var trendScore: Double
    var sourceRaw: String
    var isSaved: Bool
    var createdAt: Date

    init(
        term: String,
        searchVolume: Int = 0,
        difficulty: Double = 0,
        trendScore: Double = 0,
        source: IdeaSource = .related,
        isSaved: Bool = false
    ) {
        self.id = UUID()
        self.term = term
        self.searchVolume = searchVolume
        self.difficulty = difficulty
        self.trendScore = trendScore
        self.sourceRaw = source.rawValue
        self.isSaved = isSaved
        self.createdAt = Date()
    }

    var source: IdeaSource {
        get { IdeaSource(rawValue: sourceRaw) ?? .related }
        set { sourceRaw = newValue.rawValue }
    }
}
