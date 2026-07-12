import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var keywords: [Keyword]
    @Query private var projects: [Project]
    @State private var isRefreshing = false
    @State private var selectedPeriod: ChartPeriod = .month

    enum ChartPeriod: String, CaseIterable {
        case week, month, quarter

        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .quarter: return 90
            }
        }

        var label: LocalizedStringKey {
            switch self {
            case .week: return "period.week"
            case .month: return "period.month"
            case .quarter: return "period.quarter"
            }
        }
    }

    private var trackedKeywords: [Keyword] {
        keywords.filter(\.isTracked)
    }

    private var averagePosition: Double {
        let positions = trackedKeywords.compactMap(\.currentPosition)
        guard !positions.isEmpty else { return 0 }
        return Double(positions.reduce(0, +)) / Double(positions.count)
    }

    private var visibilityScore: Double {
        let scores = trackedKeywords.map(\.visibilityScore)
        guard !scores.isEmpty else { return 0 }
        return scores.reduce(0, +) / Double(scores.count)
    }

    private var totalTraffic: Int {
        trackedKeywords.map(\.estimatedTraffic).reduce(0, +)
    }

    private var improvedCount: Int {
        trackedKeywords.filter { $0.trend == .up }.count
    }

    private var declinedCount: Int {
        trackedKeywords.filter { $0.trend == .down }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroSection
                    metricsGrid
                    periodPicker
                    rankingChart
                    topMovers
                    recentActivity
                }
                .padding()
            }
            .background(KeywiTheme.background)
            .navigationTitle("dashboard.title")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        ReportsView()
                    } label: {
                        Image(systemName: "doc.richtext")
                    }
                    .accessibilityLabel(String(localized: "reports.title"))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await refreshAll() }
                    } label: {
                        if isRefreshing {
                            ProgressView()
                        } else {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                    .disabled(isRefreshing)
                    .accessibilityLabel(String(localized: "dashboard.refresh"))
                }
            }
            .refreshable {
                await refreshAll()
            }
            .onAppear {
                DataSeeder.seedIfNeeded(context: modelContext)
            }
        }
    }

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("dashboard.greeting")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("dashboard.overview")
                .font(.title.weight(.bold))

            HStack(spacing: 16) {
                Label("\(trackedKeywords.count) \(String(localized: "dashboard.keywords"))", systemImage: "magnifyingglass")
                Label("\(projects.count) \(String(localized: "dashboard.projects"))", systemImage: "folder")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(KeywiTheme.heroGradient.opacity(0.3))
        .glassCard()
    }

    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricCard(
                title: "metric.avgPosition",
                value: String(format: "%.1f", averagePosition),
                icon: "number",
                trend: improvedCount > declinedCount ? 5.2 : -2.1
            )
            MetricCard(
                title: "metric.visibility",
                value: String(format: "%.0f", visibilityScore),
                icon: "eye.fill",
                trend: 8.4
            )
            MetricCard(
                title: "metric.traffic",
                value: formatNumber(totalTraffic),
                icon: "arrow.up.right.circle.fill",
                trend: 12.1
            )
            MetricCard(
                title: "metric.movers",
                value: "↑\(improvedCount) ↓\(declinedCount)",
                subtitle: "metric.moversSubtitle",
                icon: "arrow.up.arrow.down"
            )
        }
    }

    private var periodPicker: some View {
        Picker("Period", selection: $selectedPeriod) {
            ForEach(ChartPeriod.allCases, id: \.self) { period in
                Text(period.label).tag(period)
            }
        }
        .pickerStyle(.segmented)
        .sensoryFeedback(.selection, trigger: selectedPeriod)
    }

    private var rankingChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("dashboard.rankingTrend")
                .font(.headline)

            RankingTrendChart(keywords: trackedKeywords, days: selectedPeriod.days)
                .frame(height: 200)
        }
        .keywiCard()
    }

    private var topMovers: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("dashboard.topMovers")
                .font(.headline)

            let movers = trackedKeywords
                .filter { $0.positionChange != 0 }
                .sorted { abs($0.positionChange) > abs($1.positionChange) }
                .prefix(5)

            if movers.isEmpty {
                Text("dashboard.noMovers")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(movers), id: \.id) { keyword in
                    KeywordRowCompact(keyword: keyword)
                }
            }
        }
        .keywiCard()
    }

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("dashboard.recentActivity")
                .font(.headline)

            ForEach(trackedKeywords.prefix(3), id: \.id) { keyword in
                HStack {
                    VStack(alignment: .leading) {
                        Text(keyword.term)
                            .font(.subheadline.weight(.medium))
                        Text(keyword.updatedAt, style: .relative)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    PositionBadge(
                        position: keyword.currentPosition,
                        trend: keyword.trend,
                        change: keyword.positionChange
                    )
                }
            }
        }
        .keywiCard()
    }

    private func refreshAll() async {
        isRefreshing = true
        HapticService.impact(.light)
        let service = TrackingService(modelContext: modelContext)
        try? await service.refreshAllKeywords()
        HapticService.success()
        isRefreshing = false
    }

    private func formatNumber(_ number: Int) -> String {
        if number >= 1000 {
            return String(format: "%.1fK", Double(number) / 1000)
        }
        return "\(number)"
    }
}

struct KeywordRowCompact: View {
    let keyword: Keyword

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(keyword.term)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                Text(keyword.project?.name ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            PositionBadge(
                position: keyword.currentPosition,
                trend: keyword.trend,
                change: keyword.positionChange
            )
        }
        .padding(.vertical, 4)
    }
}
