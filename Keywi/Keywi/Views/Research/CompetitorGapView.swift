import SwiftUI
import SwiftData
import Charts

struct CompetitorGapView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var projects: [Project]
    @State private var selectedProject: Project?
    @State private var competitorDomain = ""
    @State private var gapResults: [GapResult] = []
    @State private var isAnalyzing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                inputSection
                if !gapResults.isEmpty {
                    gapSummary
                    gapChart
                    gapList
                } else if !isAnalyzing {
                    emptyState
                }
            }
            .padding()
        }
        .background(KeywiTheme.background)
        .navigationTitle("gap.title")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            if selectedProject == nil {
                selectedProject = projects.first
            }
        }
    }

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("gap.analyze")
                .font(.headline)

            if !projects.isEmpty {
                Picker("gap.project", selection: $selectedProject) {
                    ForEach(projects, id: \.id) { project in
                        Text(project.name).tag(project as Project?)
                    }
                }
            }

            HStack {
                TextField("gap.competitorPlaceholder", text: $competitorDomain)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button {
                    analyzeGap()
                } label: {
                    if isAnalyzing {
                        ProgressView()
                    } else {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.title2)
                    }
                }
                .disabled(competitorDomain.isEmpty || isAnalyzing)
                .tint(KeywiTheme.accent)
            }
        }
        .keywiCard()
    }

    private var gapSummary: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            gapMetric(value: "\(gapResults.count)", label: "gap.totalGaps")
            gapMetric(value: "\(highOpportunityCount)", label: "gap.highOpportunity")
            gapMetric(value: "\(avgVolume)", label: "gap.avgVolume")
        }
    }

    private func gapMetric(value: String, label: LocalizedStringKey) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.weight(.bold).monospacedDigit())
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(KeywiTheme.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: KeywiTheme.smallCornerRadius))
    }

    private var gapChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("gap.opportunityChart")
                .font(.headline)

            Chart(gapResults.prefix(10), id: \.term) { gap in
                BarMark(
                    x: .value("Volume", gap.searchVolume),
                    y: .value("Keyword", gap.term)
                )
                .foregroundStyle(gap.opportunity == .high ? KeywiTheme.success : KeywiTheme.indigo)
                .cornerRadius(4)
            }
            .frame(height: 220)
        }
        .keywiCard()
    }

    private var gapList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("gap.results")
                .font(.headline)

            ForEach(gapResults, id: \.term) { gap in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(gap.term)
                            .font(.subheadline.weight(.medium))
                        HStack(spacing: 8) {
                            Text("\(gap.searchVolume) vol")
                            Text("#\(gap.competitorPosition)")
                                .foregroundStyle(KeywiTheme.danger)
                            Text("gap.yourPosition \(gap.yourPosition.map { "#\($0)" } ?? "—")")
                                .foregroundStyle(.secondary)
                        }
                        .font(.caption)
                    }
                    Spacer()
                    OpportunityBadge(level: gap.opportunity)
                }
                .padding(.vertical, 4)
            }
        }
        .keywiCard()
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.2.fill")
                .font(.largeTitle)
                .foregroundStyle(KeywiTheme.accent)
            Text("gap.empty.title")
                .font(.headline)
            Text("gap.empty.message")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
    }

    private var highOpportunityCount: Int {
        gapResults.filter { $0.opportunity == .high }.count
    }

    private var avgVolume: Int {
        guard !gapResults.isEmpty else { return 0 }
        return gapResults.map(\.searchVolume).reduce(0, +) / gapResults.count
    }

    private func analyzeGap() {
        isAnalyzing = true
        HapticService.impact(.light)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            gapResults = GapResult.mockResults(for: competitorDomain)
            isAnalyzing = false
            HapticService.success()
        }
    }
}

struct GapResult: Identifiable {
    var id: String { term }
    let term: String
    let searchVolume: Int
    let competitorPosition: Int
    let yourPosition: Int?
    let opportunity: OpportunityLevel

    enum OpportunityLevel {
        case high, medium, low
    }

    static func mockResults(for domain: String) -> [GapResult] {
        let terms = [
            ("seo audit checklist", 7800, 3, nil, OpportunityLevel.high),
            ("keyword difficulty checker", 5400, 5, 18, OpportunityLevel.high),
            ("backlink analysis tool", 4200, 2, nil, OpportunityLevel.high),
            ("content gap analysis", 3100, 7, 22, OpportunityLevel.medium),
            ("serp feature tracker", 2800, 4, nil, OpportunityLevel.high),
            ("local rank tracker", 2400, 8, 15, OpportunityLevel.medium),
            ("competitor keyword spy", 1900, 6, nil, OpportunityLevel.high),
            ("rank tracking api", 1500, 9, 35, OpportunityLevel.low)
        ]
        return terms.map { GapResult(term: $0.0, searchVolume: $0.1, competitorPosition: $0.2, yourPosition: $0.3, opportunity: $0.4) }
    }
}

struct OpportunityBadge: View {
    let level: GapResult.OpportunityLevel

    private var label: LocalizedStringKey {
        switch level {
        case .high: return "gap.opportunity.high"
        case .medium: return "gap.opportunity.medium"
        case .low: return "gap.opportunity.low"
        }
    }

    private var color: Color {
        switch level {
        case .high: return KeywiTheme.success
        case .medium: return KeywiTheme.warning
        case .low: return .secondary
        }
    }

    var body: some View {
        Text(label)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.2))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}
