import Foundation
import SwiftData

@Model
final class Project {
    var id: UUID
    var name: String
    var notes: String
    var targetDomain: String
    var createdAt: Date
    var updatedAt: Date
    var colorHex: String
  @Relationship(deleteRule: .cascade, inverse: \Keyword.project)
    var keywords: [Keyword]
  @Relationship(deleteRule: .nullify)
    var tags: [Tag]

    init(
        name: String,
        notes: String = "",
        targetDomain: String = "",
        colorHex: String = "6366F1"
    ) {
        self.id = UUID()
        self.name = name
        self.notes = notes
        self.targetDomain = targetDomain
        self.createdAt = Date()
        self.updatedAt = Date()
        self.colorHex = colorHex
        self.keywords = []
        self.tags = []
    }

    var keywordCount: Int { keywords.count }

    var averagePosition: Double {
        let positions = keywords.compactMap { $0.currentPosition }
        guard !positions.isEmpty else { return 0 }
        return positions.reduce(0, +) / Double(positions.count)
    }

    var visibilityScore: Double {
        let scores = keywords.map { $0.visibilityScore }
        guard !scores.isEmpty else { return 0 }
        return scores.reduce(0, +) / Double(scores.count)
    }
}
