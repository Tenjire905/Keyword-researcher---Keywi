import SwiftUI
import SwiftData

struct ResearchView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ResearchIdea.trendScore, order: .reverse) private var savedIdeas: [ResearchIdea]
    @State private var seedKeyword = ""
    @State private var generatedIdeas: [KeywordIdea] = []
    @State private var isGenerating = false
    @State private var selectedSource: IdeaSource?
    @State private var showContentBrief = false

    private let rankingService: RankingServiceProtocol = MockRankingService.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    generatorSection

                    if !generatedIdeas.isEmpty {
                        generatedSection
                    }

                    if !savedIdeas.isEmpty {
                        savedSection
                    }

                    trendSection
                    toolsSection
                    contentBriefSection
                }
                .padding()
            }
            .background(KeywiTheme.background)
            .navigationTitle("research.title")
            .sheet(isPresented: $showContentBrief) {
                ContentBriefView()
            }
        }
    }

    private var toolsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("research.tools")
                .font(.headline)

            NavigationLink {
                CompetitorGapView()
            } label: {
                HStack {
                    Image(systemName: "person.2.fill")
                        .foregroundStyle(KeywiTheme.teal)
                        .frame(width: 32)
                    VStack(alignment: .leading) {
                        Text("gap.title")
                            .font(.subheadline.weight(.medium))
                        Text("gap.subtitle")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .buttonStyle(.plain)
        }
        .keywiCard()
    }

    private var generatorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("research.generator")
                .font(.headline)

            HStack {
                TextField("research.seedPlaceholder", text: $seedKeyword)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button {
                    Task { await generateIdeas() }
                } label: {
                    if isGenerating {
                        ProgressView()
                    } else {
                        Image(systemName: "sparkles")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(KeywiTheme.accent)
                .disabled(seedKeyword.isEmpty || isGenerating)
            }

            Text("research.generatorHint")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .keywiCard()
    }

    private var generatedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("research.results")
                    .font(.headline)
                Spacer()
                Text("research.resultsCount \(generatedIdeas.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(generatedIdeas) { idea in
                IdeaRow(idea: idea) {
                    saveIdea(idea)
                }
            }
        }
        .keywiCard()
    }

    private var savedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("research.saved")
                .font(.headline)

            ForEach(savedIdeas, id: \.id) { idea in
                SavedIdeaRow(idea: idea)
            }
        }
        .keywiCard()
    }

    private var trendSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(KeywiTheme.teal)
                Text("research.trends")
                    .font(.headline)
            }

            let trends: [(String, Double, String)] = [
                ("AI SEO Tools", 34.2, "up"),
                ("Voice Search", 18.7, "up"),
                ("Zero-Click Searches", -5.3, "down"),
                ("E-E-A-T Content", 22.1, "up"),
                ("Local SEO Automation", 15.8, "up")
            ]

            ForEach(trends, id: \.0) { name, change, direction in
                HStack {
                    Text(name)
                        .font(.subheadline)
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: direction == "up" ? "arrow.up.right" : "arrow.down.right")
                        Text(String(format: "%.1f%%", abs(change)))
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(direction == "up" ? KeywiTheme.success : KeywiTheme.danger)
                }
            }
        }
        .keywiCard()
    }

    private var contentBriefSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "doc.richtext")
                    .foregroundStyle(KeywiTheme.accent)
                Text("research.contentBrief")
                    .font(.headline)
                Spacer()
                Text("research.aiPlaceholder")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Text("research.contentBriefDescription")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button {
                showContentBrief = true
                HapticService.impact(.medium)
            } label: {
                Label("research.generateBrief", systemImage: "sparkles")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(KeywiTheme.accent)
        }
        .keywiCard()
    }

    private func generateIdeas() async {
        isGenerating = true
        HapticService.impact(.light)
        do {
            generatedIdeas = try await rankingService.generateKeywordIdeas(seed: seedKeyword, limit: 10)
            HapticService.success()
        } catch {
            HapticService.error()
        }
        isGenerating = false
    }

    private func saveIdea(_ idea: KeywordIdea) {
        let researchIdea = ResearchIdea(
            term: idea.term,
            searchVolume: idea.searchVolume,
            difficulty: idea.difficulty,
            trendScore: idea.trendScore,
            source: idea.source,
            isSaved: true
        )
        modelContext.insert(researchIdea)
        try? modelContext.save()
        HapticService.success()
    }
}

struct IdeaRow: View {
    let idea: KeywordIdea
    let onSave: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(idea.term)
                    .font(.subheadline.weight(.medium))

                HStack(spacing: 8) {
                    Text("\(idea.searchVolume) vol")
                    DifficultyBadge(difficulty: idea.difficulty)
                    Image(systemName: idea.source.icon)
                        .font(.caption)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Button(action: onSave) {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(KeywiTheme.accent)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(String(localized: "research.saveIdea"))
        }
        .padding(.vertical, 4)
    }
}

struct SavedIdeaRow: View {
    let idea: ResearchIdea

    var body: some View {
        HStack {
            Image(systemName: idea.source.icon)
                .foregroundStyle(KeywiTheme.teal)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(idea.term)
                    .font(.subheadline.weight(.medium))
                Text("\(idea.searchVolume) vol · \(String(format: "%.0f", idea.difficulty))% diff")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if idea.trendScore > 0 {
                Image(systemName: "arrow.up.right")
                    .font(.caption)
                    .foregroundStyle(KeywiTheme.success)
            }
        }
    }
}
