import Foundation

/// Protocol for SERP ranking data providers.
/// Implement with SerpApi or Google Search Console API.
protocol RankingServiceProtocol: Sendable {
    func fetchRanking(for keyword: String, location: String, device: SearchDevice) async throws -> RankingResult
    func fetchRankings(for keywords: [String], location: String, device: SearchDevice) async throws -> [RankingResult]
    func generateKeywordIdeas(seed: String, limit: Int) async throws -> [KeywordIdea]
}

struct RankingResult: Sendable {
    let keyword: String
    let position: Int
    let url: String
    let date: Date
    let device: SearchDevice
    let location: String
    let competitors: [CompetitorResult]
}

struct CompetitorResult: Sendable {
    let domain: String
    let position: Int
    let url: String
}

struct KeywordIdea: Sendable, Identifiable {
    let id = UUID()
    let term: String
    let searchVolume: Int
    let difficulty: Double
    let trendScore: Double
    let source: IdeaSource
}

enum RankingServiceError: LocalizedError {
    case networkUnavailable
    case apiKeyMissing
    case rateLimited
    case invalidResponse
    case keywordNotFound

    var errorDescription: String? {
        switch self {
        case .networkUnavailable: return String(localized: "error.networkUnavailable")
        case .apiKeyMissing: return String(localized: "error.apiKeyMissing")
        case .rateLimited: return String(localized: "error.rateLimited")
        case .invalidResponse: return String(localized: "error.invalidResponse")
        case .keywordNotFound: return String(localized: "error.keywordNotFound")
        }
    }
}
