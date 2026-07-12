import SwiftUI
import SwiftData
import Charts

struct KeywordDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var keyword: Keyword
    @State private var isRefreshing = false
    @State private var selectedDevice: SearchDevice = .desktop
    @State private var showEditSheet = false
    @State private var aiInsight: String = ""

    private var sortedRankings: [RankingRecord] {
        keyword.rankings
            .filter { $0.device == selectedDevice }
            .sorted { $0.date < $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerSection
                statsGrid
                devicePicker
                rankingHistoryChart
                aiInsightSection
                detailsSection
            }
            .padding()
        }
        .background(KeywiTheme.background)
        .navigationTitle(keyword.term)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        showEditSheet = true
                    } label: {
                        Label("action.edit", systemImage: "pencil")
                    }

                    Button {
                        Task { await refresh() }
                    } label: {
                        Label("action.refresh", systemImage: "arrow.clockwise")
                    }

                    if let url = ExportService.exportRankingsCSV(keyword) {
                        ShareLink(item: url) {
                            Label("action.exportCSV", systemImage: "square.and.arrow.up")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditKeywordView(keyword: keyword)
        }
        .onAppear {
            generateAIInsight()
        }
    }

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                PositionBadge(
                    position: keyword.currentPosition,
                    trend: keyword.trend,
                    change: keyword.positionChange
                )
                .font(.largeTitle)

                HStack {
                    DifficultyBadge(difficulty: keyword.difficulty)

                    if keyword.isAtTarget {
                        Label("keyword.atTarget", systemImage: "checkmark.seal.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(KeywiTheme.success)
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("keyword.target")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("#\(keyword.targetPosition)")
                    .font(.title2.weight(.bold).monospacedDigit())
            }
        }
        .keywiCard()
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            statItem(title: "keyword.volume", value: formatNumber(keyword.searchVolume), icon: "magnifyingglass")
            statItem(title: "keyword.traffic", value: formatNumber(keyword.estimatedTraffic), icon: "arrow.up.right")
            statItem(title: "keyword.visibility", value: String(format: "%.0f", keyword.visibilityScore), icon: "eye")
        }
    }

    private func statItem(title: LocalizedStringKey, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(KeywiTheme.accent)
            Text(value)
                .font(.headline.monospacedDigit())
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(KeywiTheme.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: KeywiTheme.smallCornerRadius))
    }

    private var devicePicker: some View {
        Picker("Device", selection: $selectedDevice) {
            ForEach(SearchDevice.allCases) { device in
                Label(device.displayName, systemImage: device.icon).tag(device)
            }
        }
        .pickerStyle(.segmented)
    }

    private var rankingHistoryChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("keyword.rankingHistory")
                .font(.headline)

            if sortedRankings.isEmpty {
                Text("chart.noDataMessage")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(height: 200)
            } else {
                Chart(sortedRankings, id: \.id) { record in
                    LineMark(
                        x: .value("Date", record.date),
                        y: .value("Position", record.position)
                    )
                    .foregroundStyle(KeywiTheme.accent)
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("Date", record.date),
                        y: .value("Position", record.position)
                    )
                    .foregroundStyle(KeywiTheme.teal)
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let pos = value.as(Int.self) {
                                Text("#\(pos)")
                            }
                        }
                    }
                }
                .frame(height: 200)
            }
        }
        .keywiCard()
    }

    private var aiInsightSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(KeywiTheme.accent)
                Text("keyword.aiInsight")
                    .font(.headline)
                Spacer()
                Text("keyword.aiPlaceholder")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Text(aiInsight)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .keywiCard()
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("keyword.details")
                .font(.headline)

            detailRow(label: "keyword.location", value: keyword.location, icon: "mappin")
            detailRow(label: "keyword.device", value: keyword.device.rawValue.capitalized, icon: keyword.device.icon)
            detailRow(label: "keyword.project", value: keyword.project?.name ?? "—", icon: "folder")
            detailRow(label: "keyword.created", value: keyword.createdAt.formatted(date: .abbreviated, time: .omitted), icon: "calendar")

            if !keyword.notes.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Label("keyword.notes", systemImage: "note.text")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(keyword.notes)
                        .font(.subheadline)
                }
            }
        }
        .keywiCard()
    }

    private func detailRow(label: LocalizedStringKey, value: String, icon: String) -> some View {
        HStack {
            Label(label, systemImage: icon)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium))
        }
    }

    private func refresh() async {
        isRefreshing = true
        let service = TrackingService(modelContext: modelContext)
        try? await service.refreshKeyword(keyword)
        generateAIInsight()
        HapticService.success()
        isRefreshing = false
    }

    private func generateAIInsight() {
        let pos = keyword.currentPosition ?? 0
        let trend = keyword.trend

        switch trend {
        case .up:
            aiInsight = String(localized: "insight.improving \(pos) \(keyword.positionChange)")
        case .down:
            aiInsight = String(localized: "insight.declining \(pos) \(abs(keyword.positionChange))")
        case .stable:
            aiInsight = String(localized: "insight.stable \(pos)")
        case .new:
            aiInsight = String(localized: "insight.new")
        }
    }

    private func formatNumber(_ n: Int) -> String {
        n >= 1000 ? String(format: "%.1fK", Double(n) / 1000) : "\(n)"
    }
}
