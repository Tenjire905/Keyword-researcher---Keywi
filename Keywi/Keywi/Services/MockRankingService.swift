import Foundation

/// Mock ranking service with realistic SEO data for development and demos.
final class MockRankingService: RankingServiceProtocol, @unchecked Sendable {
    static let shared = MockRankingService()

    private let competitors = [
        "competitor-a.com", "competitor-b.de", "industry-leader.com",
        "seo-tools.io", "content-hub.net", "marketing-pro.de"
    ]

    private let ideaSeeds: [String: [String]] = [
        "seo": ["seo tools", "seo audit", "seo checklist", "seo strategy 2026", "local seo tips"],
        "keyword": ["keyword research tool", "keyword planner alternative", "long tail keywords", "keyword difficulty"],
        "content": ["content marketing strategy", "blog post ideas", "content brief template", "ai content writing"],
        "marketing": ["digital marketing trends", "marketing automation", "conversion optimization", "email marketing roi"]
    ]

    func fetchRanking(for keyword: String, location: String, device: SearchDevice) async throws -> RankingResult {
        try await Task.sleep(for: .milliseconds(Int.random(in: 200...800)))

        let hash = abs(keyword.hashValue)
        let position = (hash % 50) + 1
        let domain = competitors[hash % competitors.count]

        return RankingResult(
            keyword: keyword,
            position: position,
            url: "https://example.com/\(keyword.replacingOccurrences(of: " ", with: "-"))",
            date: Date(),
            device: device,
            location: location,
            competitors: generateCompetitors(for: keyword, count: 5)
        )
    }

    func fetchRankings(for keywords: [String], location: String, device: SearchDevice) async throws -> [RankingResult] {
        var results: [RankingResult] = []
        for keyword in keywords {
            let result = try await fetchRanking(for: keyword, location: location, device: device)
            results.append(result)
        }
        return results
    }

    func generateKeywordIdeas(seed: String, limit: Int) async throws -> [KeywordIdea] {
        try await Task.sleep(for: .milliseconds(500))

        let lowercased = seed.lowercased()
        var ideas: [KeywordIdea] = []

        for (key, terms) in ideaSeeds {
            if lowercased.contains(key) || key.contains(lowercased) {
                for term in terms.prefix(limit) {
                    ideas.append(makeIdea(term: term))
                }
            }
        }

        if ideas.count < limit {
            let generated = [
                "\(seed) guide", "\(seed) tips", "\(seed) best practices",
                "how to \(seed)", "\(seed) for beginners", "\(seed) tools",
                "\(seed) examples", "\(seed) strategy", "best \(seed)",
                "\(seed) vs alternatives"
            ]
            for term in generated where ideas.count < limit {
                if !ideas.contains(where: { $0.term == term }) {
                    ideas.append(makeIdea(term: term))
                }
            }
        }

        return Array(ideas.prefix(limit))
    }

    private func makeIdea(term: String) -> KeywordIdea {
        let hash = abs(term.hashValue)
        return KeywordIdea(
            term: term,
            searchVolume: (hash % 50000) + 100,
            difficulty: Double(hash % 100),
            trendScore: Double((hash % 200) - 100) / 10.0,
            source: IdeaSource.allCases[hash % IdeaSource.allCases.count]
        )
    }

    private func generateCompetitors(for keyword: String, count: Int) -> [CompetitorResult] {
        let hash = abs(keyword.hashValue)
        return (0..<count).map { index in
            let domain = competitors[(hash + index) % competitors.count]
            return CompetitorResult(
                domain: domain,
                position: index + 1,
                url: "https://\(domain)/\(keyword.replacingOccurrences(of: " ", with: "-"))"
            )
        }
    }
}

/// Placeholder for SerpApi integration.
/// Set API key in Settings → API Configuration.
final class SerpApiRankingService: RankingServiceProtocol, @unchecked Sendable {
    private let apiKey: String
    private let fallback = MockRankingService.shared

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func fetchRanking(for keyword: String, location: String, device: SearchDevice) async throws -> RankingResult {
        guard !apiKey.isEmpty else {
            throw RankingServiceError.apiKeyMissing
        }
        // TODO: Implement SerpApi HTTP request
        // Endpoint: https://serpapi.com/search.json?q=\(keyword)&location=\(location)&device=\(device)
        return try await fallback.fetchRanking(for: keyword, location: location, device: device)
    }

    func fetchRankings(for keywords: [String], location: String, device: SearchDevice) async throws -> [RankingResult] {
        try await withThrowingTaskGroup(of: RankingResult.self) { group in
            for keyword in keywords {
                group.addTask {
                    try await self.fetchRanking(for: keyword, location: location, device: device)
                }
            }
            return try await group.reduce(into: []) { $0.append($1) }
        }
    }

    func generateKeywordIdeas(seed: String, limit: Int) async throws -> [KeywordIdea] {
        try await fallback.generateKeywordIdeas(seed: seed, limit: limit)
    }
}
