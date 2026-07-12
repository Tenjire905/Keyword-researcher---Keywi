import SwiftUI
import SwiftData

struct AddKeywordView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var projects: [Project]

    @State private var term = ""
    @State private var targetPosition = 10
    @State private var location = "Germany"
    @State private var device: SearchDevice = .desktop
    @State private var notes = ""
    @State private var selectedProject: Project?
    @State private var isSaving = false

    private var isValid: Bool {
        !term.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("keywords.add.section.keyword") {
                    TextField("keywords.add.term", text: $term)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Stepper("keywords.add.target \(targetPosition)", value: $targetPosition, in: 1...100)
                }

                Section("keywords.add.section.tracking") {
                    TextField("keywords.add.location", text: $location)

                    Picker("keywords.add.device", selection: $device) {
                        ForEach(SearchDevice.allCases) { d in
                            Label(d.displayName, systemImage: d.icon).tag(d)
                        }
                    }

                    if !projects.isEmpty {
                        Picker("keywords.add.project", selection: $selectedProject) {
                            Text("keywords.add.noProject").tag(nil as Project?)
                            ForEach(projects, id: \.id) { project in
                                Text(project.name).tag(project as Project?)
                            }
                        }
                    }
                }

                Section("keywords.add.section.notes") {
                    TextField("keywords.add.notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("keywords.add")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("action.cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("action.save") { save() }
                        .disabled(!isValid || isSaving)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .sensoryFeedback(.success, trigger: isSaving)
    }

    private func save() {
        let trimmed = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        isSaving = true
        let keyword = Keyword(
            term: trimmed,
            targetPosition: targetPosition,
            location: location,
            device: device,
            notes: notes,
            project: selectedProject
        )
        modelContext.insert(keyword)

        Task {
            let service = TrackingService(modelContext: modelContext)
            try? await service.refreshKeyword(keyword)
            HapticService.success()
            dismiss()
        }
    }
}

struct EditKeywordView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var keyword: Keyword
    @Query private var projects: [Project]

    var body: some View {
        NavigationStack {
            Form {
                Section("keywords.add.section.keyword") {
                    TextField("keywords.add.term", text: $keyword.term)
                    Stepper("keywords.add.target \(keyword.targetPosition)", value: $keyword.targetPosition, in: 1...100)
                }

                Section("keywords.add.section.tracking") {
                    TextField("keywords.add.location", text: $keyword.location)
                    Picker("keywords.add.device", selection: $keyword.device) {
                        ForEach(SearchDevice.allCases) { d in
                            Label(d.displayName, systemImage: d.icon).tag(d)
                        }
                    }
                    Toggle("keywords.tracked", isOn: $keyword.isTracked)
                }

                Section("keywords.add.section.notes") {
                    TextField("keywords.add.notes", text: $keyword.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("action.edit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("action.done") { dismiss() }
                }
            }
        }
    }
}

struct BulkImportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var projects: [Project]

    @State private var inputText = ""
    @State private var selectedProject: Project?
    @State private var importCount = 0
    @State private var isImporting = false

    private var parsedKeywords: [String] {
        inputText
            .components(separatedBy: .newlines)
            .flatMap { $0.components(separatedBy: ",") }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("keywords.bulk.description")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                TextEditor(text: $inputText)
                    .font(.body.monospaced())
                    .frame(minHeight: 200)
                    .padding(8)
                    .background(KeywiTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: KeywiTheme.smallCornerRadius))
                    .overlay(
                        RoundedRectangle(cornerRadius: KeywiTheme.smallCornerRadius)
                            .stroke(KeywiTheme.cardBorder)
                    )

                if !projects.isEmpty {
                    Picker("keywords.add.project", selection: $selectedProject) {
                        Text("keywords.add.noProject").tag(nil as Project?)
                        ForEach(projects, id: \.id) { project in
                            Text(project.name).tag(project as Project?)
                        }
                    }
                }

                HStack {
                    Text("keywords.bulk.count \(parsedKeywords.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }

                Spacer()
            }
            .padding()
            .navigationTitle("keywords.bulkImport")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("action.cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("keywords.bulk.import") { importKeywords() }
                        .disabled(parsedKeywords.isEmpty || isImporting)
                }
            }
        }
        .sensoryFeedback(.success, trigger: importCount)
    }

    private func importKeywords() {
        isImporting = true
        for term in parsedKeywords {
            let keyword = Keyword(term: term, project: selectedProject)
            modelContext.insert(keyword)
        }
        try? modelContext.save()
        importCount = parsedKeywords.count
        HapticService.success()
        dismiss()
    }
}
