import Foundation
import SwiftUI

enum ExportService {
    static func exportKeywordsCSV(_ keywords: [Keyword]) -> URL? {
        var csv = "Keyword,Position,Target,Volume,Difficulty,Traffic,Location,Device,Project\n"

        for keyword in keywords {
            let position = keyword.currentPosition.map(String.init) ?? "N/A"
            let project = keyword.project?.name ?? ""
            csv += "\"\(keyword.term)\",\(position),\(keyword.targetPosition),\(keyword.searchVolume),\(keyword.difficulty),\(keyword.estimatedTraffic),\"\(keyword.location)\",\(keyword.deviceRaw),\"\(project)\"\n"
        }

        return writeToTempFile(content: csv, filename: "keywi-keywords.csv")
    }

    static func exportRankingsCSV(_ keyword: Keyword) -> URL? {
        var csv = "Date,Position,URL,Device,Location\n"
        let sorted = keyword.rankings.sorted { $0.date < $1.date }

        let formatter = ISO8601DateFormatter()
        for record in sorted {
            csv += "\(formatter.string(from: record.date)),\(record.position),\"\(record.url)\",\(record.deviceRaw),\"\(record.location)\"\n"
        }

        return writeToTempFile(content: csv, filename: "keywi-rankings-\(keyword.term).csv")
    }

    static func exportProjectReport(_ project: Project) -> URL? {
        var report = """
        Keywi – Keyword Researcher
        Project Report: \(project.name)
        Generated: \(Date().formatted())
        Domain: \(project.targetDomain)

        ─────────────────────────────────
        SUMMARY
        ─────────────────────────────────
        Keywords: \(project.keywordCount)
        Avg. Position: \(String(format: "%.1f", project.averagePosition))
        Visibility Score: \(String(format: "%.1f", project.visibilityScore))

        ─────────────────────────────────
        KEYWORDS
        ─────────────────────────────────

        """

        for keyword in project.keywords.sorted(by: { ($0.currentPosition ?? 999) < ($1.currentPosition ?? 999) }) {
            let pos = keyword.currentPosition.map { "#\($0)" } ?? "—"
            report += "\(pos)  \(keyword.term)  (Vol: \(keyword.searchVolume), Traffic: \(keyword.estimatedTraffic))\n"
        }

        return writeToTempFile(content: report, filename: "keywi-report-\(project.name).txt")
    }

    private static func writeToTempFile(content: String, filename: String) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
