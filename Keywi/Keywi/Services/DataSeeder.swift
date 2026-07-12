import Foundation
import SwiftData

@MainActor
final class DataSeeder {
    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<Project>()
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }

        seedMockData(context: context)
    }

    static func seedMockData(context: ModelContext) {
        let seoTag = Tag(name: "SEO", colorHex: "6366F1")
        let contentTag = Tag(name: "Content", colorHex: "14B8A6")
        let localTag = Tag(name: "Local SEO", colorHex: "22C55E")

        context.insert(seoTag)
        context.insert(contentTag)
        context.insert(localTag)

        let mainProject = Project(
            name: "Keywi Blog",
            notes: "Main content marketing campaign for the Keywi blog.",
            targetDomain: "keywi.app",
            colorHex: "6366F1"
        )
        mainProject.tags = [seoTag, contentTag]

        let localProject = Project(
            name: "Local SEO Berlin",
            notes: "Local search optimization for Berlin market.",
            targetDomain: "keywi.app/berlin",
            colorHex: "14B8A6"
        )
        localProject.tags = [localTag]

        context.insert(mainProject)
        context.insert(localProject)

        let keywordData: [(String, Int, Int, Double, Int)] = [
            ("keyword research tool", 3, 12500, 45.0, 890),
            ("seo ranking tracker", 7, 8200, 52.0, 420),
            ("google position checker", 12, 6100, 38.0, 180),
            ("serp analysis tool", 5, 4800, 61.0, 310),
            ("content marketing strategy", 15, 22000, 42.0, 650),
            ("long tail keywords", 8, 9400, 35.0, 520),
            ("competitor keyword analysis", 4, 3600, 58.0, 240),
            ("local seo berlin", 2, 1900, 28.0, 380),
            ("seo audit checklist", 11, 7800, 33.0, 290),
            ("ai content brief", 6, 5400, 47.0, 410)
        ]

        for (term, currentPos, volume, difficulty, traffic) in keywordData {
            let keyword = Keyword(
                term: term,
                targetPosition: 10,
                location: term.contains("berlin") ? "Berlin, Germany" : "Germany",
                device: .desktop,
                searchVolume: volume,
                difficulty: difficulty,
                estimatedTraffic: traffic,
                project: mainProject
            )
            context.insert(keyword)

            let calendar = Calendar.current
            for dayOffset in (0..<30).reversed() {
                guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) else { continue }
                let variance = Int.random(in: -3...3)
                let position = max(1, min(50, currentPos + variance + (dayOffset > 15 ? 2 : 0)))
                let record = RankingRecord(
                    position: position,
                    url: "https://keywi.app/\(term.replacingOccurrences(of: " ", with: "-"))",
                    date: date,
                    device: .desktop,
                    location: keyword.location,
                    keyword: keyword
                )
                context.insert(record)
            }
        }

        let localKeywords = [
            ("seo agentur berlin", 4, 3200, 55.0, 210),
            ("suchmaschinenoptimierung berlin", 9, 2800, 48.0, 150)
        ]

        for (term, currentPos, volume, difficulty, traffic) in localKeywords {
            let keyword = Keyword(
                term: term,
                targetPosition: 5,
                location: "Berlin, Germany",
                device: .mobile,
                searchVolume: volume,
                difficulty: difficulty,
                estimatedTraffic: traffic,
                project: localProject
            )
            context.insert(keyword)

            for dayOffset in (0..<14).reversed() {
                guard let date = Calendar.current.date(byAdding: .day, value: -dayOffset, to: Date()) else { continue }
                let record = RankingRecord(
                    position: max(1, currentPos + Int.random(in: -2...2)),
                    url: "https://keywi.app/berlin",
                    date: date,
                    device: .mobile,
                    keyword: keyword
                )
                context.insert(record)
            }
        }

        let competitorData = [
            ("competitor-a.com", 28.5, 8.2, 45),
            ("industry-leader.com", 22.1, 5.4, 38),
            ("seo-tools.io", 18.7, 11.3, 32),
            ("content-hub.net", 15.2, 14.8, 28)
        ]

        for (domain, sov, avgPos, count) in competitorData {
            let competitor = Competitor(
                domain: domain,
                shareOfVoice: sov,
                averagePosition: avgPos,
                keywordCount: count,
                project: mainProject
            )
            context.insert(competitor)
        }

        let ideas = [
            ("seo automation tools", 4200, 44.0, 12.5, IdeaSource.trends),
            ("voice search optimization", 6800, 51.0, 28.3, IdeaSource.ai),
            ("how to improve domain authority", 9100, 39.0, 5.2, IdeaSource.questions),
            ("competitor backlink analysis", 3400, 62.0, -3.1, IdeaSource.competitor)
        ]

        for (term, volume, difficulty, trend, source) in ideas {
            let idea = ResearchIdea(
                term: term,
                searchVolume: volume,
                difficulty: difficulty,
                trendScore: trend,
                source: source
            )
            context.insert(idea)
        }

        try? context.save()
    }
}
