import Foundation
import SwiftData

@Model
final class Competitor {
    var id: UUID
    var domain: String
    var shareOfVoice: Double
    var averagePosition: Double
    var keywordCount: Int
    var createdAt: Date
    var project: Project?

    init(
        domain: String,
        shareOfVoice: Double = 0,
        averagePosition: Double = 0,
        keywordCount: Int = 0,
        project: Project? = nil
    ) {
        self.id = UUID()
        self.domain = domain
        self.shareOfVoice = shareOfVoice
        self.averagePosition = averagePosition
        self.keywordCount = keywordCount
        self.createdAt = Date()
        self.project = project
    }
}
