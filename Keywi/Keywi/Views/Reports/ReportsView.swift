import SwiftUI
import SwiftData
import Charts

struct ReportsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var keywords: [Keyword]
    @Query private var projects: [Project]
    @State private var selectedPeriod: ReportPeriod = .month
    @State private var selectedProject: Project?
    @State private var isGenerating = false

    enum ReportPeriod: String, CaseIterable {
        case week, month, quarter

        var label: LocalizedStringKey {
            switch self {
            case .week: return "period.week"
            case .month: return "period.month"
            case .quarter: return "period.quarter"
            }
        }

        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .quarter: return 90
            }
        }
    }

    private var filteredKeywords: [Keyword] {
        guard let project = selectedProject else { return keywords }
        return keywords.filter { $0.project?.id == project.id }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                periodPicker
                projectFilter
                summaryCards
                visibilityChart
                trafficChart
                exportSection
            }
            .padding()
        }
        .background(KeywiTheme.background)
        .navigationTitle("reports.title")
        .navigationBarTitleDisplayMode(.large)
    }

    private var periodPicker: some View {
        Picker("Period", selection: $selectedPeriod) {
            ForEach(ReportPeriod.allCases, id: \.self) { period in
                Text(period.label).tag(period)
            }
        }
        .pickerStyle(.segmented)
        .sensoryFeedback(.selection, trigger: selectedPeriod)
    }

    private var projectFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "reports.allProjects", isSelected: selectedProject == nil) {
                    selectedProject = nil
                }
                ForEach(projects, id: \.id) { project in
                    FilterChip(title: LocalizedStringKey(project.name), isSelected: selectedProject?.id == project.id) {
                        selectedProject = project
                    }
                }
            }
        }
    }

    private var summaryCards: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricCard(
                title: "metric.avgPosition",
                value: String(format: "%.1f", averagePosition),
                icon: "number"
            )
            MetricCard(
                title: "metric.visibility",
                value: String(format: "%.0f", visibilityScore),
                icon: "eye.fill"
            )
            MetricCard(
                title: "metric.traffic",
                value: formatNumber(totalTraffic),
                icon: "arrow.up.right.circle.fill"
            )
            MetricCard(
                title: "reports.keywordsTracked",
                value: "\(filteredKeywords.count)",
                icon: "magnifyingglass"
            )
        }
    }

    private var visibilityChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("reports.visibilityTrend")
                .font(.headline)
            RankingTrendChart(keywords: filteredKeywords, days: selectedPeriod.days)
                .frame(height: 180)
        }
        .keywiCard()
    }

    private var trafficChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("reports.trafficByKeyword")
                .font(.headline)

            Chart(filteredKeywords.prefix(8), id: \.id) { keyword in
                BarMark(
                    x: .value("Traffic", keyword.estimatedTraffic),
                    y: .value("Keyword", keyword.term)
                )
                .foregroundStyle(KeywiTheme.accentGradient)
                .cornerRadius(4)
            }
            .frame(height: 200)
        }
        .keywiCard()
    }

    private var exportSection: some View {
        VStack(spacing: 12) {
            Button {
                generatePDFReport()
            } label: {
                Label("reports.generatePDF", systemImage: "doc.richtext.fill")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(KeywiTheme.accent)
            .disabled(isGenerating)

            if let url = ExportService.exportKeywordsCSV(filteredKeywords) {
                ShareLink(item: url) {
                    Label("reports.exportCSV", systemImage: "tablecells")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var averagePosition: Double {
        let positions = filteredKeywords.compactMap(\.currentPosition)
        guard !positions.isEmpty else { return 0 }
        return Double(positions.reduce(0, +)) / Double(positions.count)
    }

    private var visibilityScore: Double {
        let scores = filteredKeywords.map(\.visibilityScore)
        guard !scores.isEmpty else { return 0 }
        return scores.reduce(0, +) / Double(scores.count)
    }

    private var totalTraffic: Int {
        filteredKeywords.map(\.estimatedTraffic).reduce(0, +)
    }

    private func formatNumber(_ n: Int) -> String {
        n >= 1000 ? String(format: "%.1fK", Double(n) / 1000) : "\(n)"
    }

    private func generatePDFReport() {
        isGenerating = true
        HapticService.impact(.medium)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isGenerating = false
            HapticService.success()
        }
    }
}

struct FilterChip: View {
    let title: LocalizedStringKey
    let isSelected: Bool
    let action: () -> Void

    init(title: LocalizedStringKey, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.action = action
    }

    init(title: String, isSelected: Bool, action: @escaping () -> Void) {
        self.title = LocalizedStringKey(title)
        self.isSelected = isSelected
        self.action = action
    }

    var body: some View {
        Button(action: {
            action()
            HapticService.selection()
        }) {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? KeywiTheme.accent : KeywiTheme.surfaceElevated)
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(KeywiTheme.cardBorder, lineWidth: isSelected ? 0 : 1)
                )
        }
        .buttonStyle(.plain)
    }
}
