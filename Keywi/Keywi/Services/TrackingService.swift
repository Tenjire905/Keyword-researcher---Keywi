import Foundation
import SwiftData

@MainActor
final class TrackingService {
    private let rankingService: RankingServiceProtocol
    private let modelContext: ModelContext

    init(rankingService: RankingServiceProtocol = MockRankingService.shared, modelContext: ModelContext) {
        self.rankingService = rankingService
        self.modelContext = modelContext
    }

    func refreshKeyword(_ keyword: Keyword) async throws {
        let result = try await rankingService.fetchRanking(
            for: keyword.term,
            location: keyword.location,
            device: keyword.device
        )

        let record = RankingRecord(
            position: result.position,
            url: result.url,
            date: result.date,
            device: result.device,
            location: result.location,
            keyword: keyword
        )
        modelContext.insert(record)
        keyword.updatedAt = Date()
        try modelContext.save()
    }

    func refreshAllKeywords() async throws {
        let descriptor = FetchDescriptor<Keyword>(
            predicate: #Predicate { $0.isTracked }
        )
        let keywords = try modelContext.fetch(descriptor)

        for keyword in keywords {
            try await refreshKeyword(keyword)
        }
    }

    func refreshProject(_ project: Project) async throws {
        for keyword in project.keywords where keyword.isTracked {
            try await refreshKeyword(keyword)
        }
    }
}
