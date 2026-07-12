import SwiftUI
import SwiftData
import Charts

struct ProjectListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Project.updatedAt, order: .reverse) private var projects: [Project]
    @State private var showAddSheet = false
    @State private var selectedProject: Project?

    var body: some View {
        NavigationStack {
            Group {
                if projects.isEmpty {
                    EmptyStateView(
                        icon: "folder",
                        title: "projects.empty.title",
                        message: "projects.empty.message",
                        actionTitle: "projects.add"
                    ) {
                        showAddSheet = true
                    }
                } else {
                    projectList
                }
            }
            .background(KeywiTheme.background)
            .navigationTitle("projects.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(KeywiTheme.accent)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddProjectView()
            }
            .navigationDestination(item: $selectedProject) { project in
                ProjectDetailView(project: project)
            }
        }
    }

    private var projectList: some View {
        List {
            ForEach(projects, id: \.id) { project in
                Button {
                    selectedProject = project
                    HapticService.selection()
                } label: {
                    ProjectRow(project: project)
                }
                .buttonStyle(.plain)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        modelContext.delete(project)
                        try? modelContext.save()
                    } label: {
                        Label("action.delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}

struct ProjectRow: View {
    let project: Project

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: project.colorHex) ?? KeywiTheme.indigo)
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "folder.fill")
                        .foregroundStyle(.white)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(project.name)
                    .font(.body.weight(.medium))

                HStack(spacing: 8) {
                    Text("\(project.keywordCount) keywords")
                    if !project.targetDomain.isEmpty {
                        Text(project.targetDomain)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%.1f", project.averagePosition))
                    .font(.headline.monospacedDigit())
                Text("metric.avgPosition")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ProjectDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var project: Project
    @State private var isRefreshing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                projectHeader
                projectMetrics
                competitorSection
                keywordSection
                heatmapSection
            }
            .padding()
        }
        .background(KeywiTheme.background)
        .navigationTitle(project.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        Task { await refreshProject() }
                    } label: {
                        Label("action.refresh", systemImage: "arrow.clockwise")
                    }

                    if let url = ExportService.exportProjectReport(project) {
                        ShareLink(item: url) {
                            Label("action.exportReport", systemImage: "doc.text")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
    }

    private var projectHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !project.targetDomain.isEmpty {
                Label(project.targetDomain, systemImage: "globe")
                    .font(.subheadline)
                    .foregroundStyle(KeywiTheme.teal)
            }

            if !project.notes.isEmpty {
                Text(project.notes)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if !project.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(project.tags, id: \.id) { tag in
                            Text(tag.name)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color(hex: tag.colorHex)?.opacity(0.2) ?? KeywiTheme.indigo.opacity(0.2))
                                .foregroundStyle(Color(hex: tag.colorHex) ?? KeywiTheme.indigo)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .keywiCard()
    }

    private var projectMetrics: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricCard(
                title: "metric.avgPosition",
                value: String(format: "%.1f", project.averagePosition),
                icon: "number"
            )
            MetricCard(
                title: "metric.visibility",
                value: String(format: "%.0f", project.visibilityScore),
                icon: "eye.fill"
            )
        }
    }

    private var competitorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("projects.competitors")
                .font(.headline)

            let descriptor = FetchDescriptor<Competitor>()
            let competitors = (try? modelContext.fetch(descriptor))?.filter { $0.project?.id == project.id } ?? []

            if competitors.isEmpty {
                Text("projects.noCompetitors")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(competitors, id: \.id) { competitor in
                    HStack {
                        Text(competitor.domain)
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text(String(format: "%.1f%%", competitor.shareOfVoice))
                                .font(.caption.weight(.semibold))
                            Text("projects.shareOfVoice")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .keywiCard()
    }

    private var keywordSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("projects.keywords \(project.keywordCount)")
                .font(.headline)

            KeywordComparisonChart(keywords: project.keywords)

            ForEach(project.keywords.sorted(by: { ($0.currentPosition ?? 999) < ($1.currentPosition ?? 999) }), id: \.id) { keyword in
                KeywordRowCompact(keyword: keyword)
            }
        }
        .keywiCard()
    }

    private var heatmapSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("projects.heatmap")
                .font(.headline)
            VisibilityHeatmap(keywords: project.keywords)
        }
        .keywiCard()
    }

    private func refreshProject() async {
        isRefreshing = true
        let service = TrackingService(modelContext: modelContext)
        try? await service.refreshProject(project)
        HapticService.success()
        isRefreshing = false
    }
}

struct AddProjectView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var domain = ""
    @State private var notes = ""
    @State private var selectedColor = "6366F1"

    private let colors = ["6366F1", "14B8A6", "22C55E", "F59E0B", "EF4444", "8B5CF6"]

    var body: some View {
        NavigationStack {
            Form {
                Section("projects.add.section") {
                    TextField("projects.add.name", text: $name)
                    TextField("projects.add.domain", text: $domain)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("projects.add.notes") {
                    TextField("projects.add.notesPlaceholder", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("projects.add.color") {
                    HStack(spacing: 12) {
                        ForEach(colors, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex) ?? KeywiTheme.indigo)
                                .frame(width: 32, height: 32)
                                .overlay {
                                    if selectedColor == hex {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.white)
                                            .font(.caption.weight(.bold))
                                    }
                                }
                                .onTapGesture {
                                    selectedColor = hex
                                    HapticService.selection()
                                }
                        }
                    }
                }
            }
            .navigationTitle("projects.add")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("action.cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("action.save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let project = Project(
            name: name.trimmingCharacters(in: .whitespaces),
            notes: notes,
            targetDomain: domain,
            colorHex: selectedColor
        )
        modelContext.insert(project)
        try? modelContext.save()
        HapticService.success()
        dismiss()
    }
}
