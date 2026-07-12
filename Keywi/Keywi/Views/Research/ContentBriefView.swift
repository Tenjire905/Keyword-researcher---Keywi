import SwiftUI

struct ContentBriefView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var keyword = ""
    @State private var targetAudience = ""
    @State private var contentType: ContentType = .blogPost
    @State private var isGenerating = false
    @State private var brief: ContentBrief?

    enum ContentType: String, CaseIterable {
        case blogPost, landingPage, productPage, guide

        var label: LocalizedStringKey {
            switch self {
            case .blogPost: return "brief.type.blog"
            case .landingPage: return "brief.type.landing"
            case .productPage: return "brief.type.product"
            case .guide: return "brief.type.guide"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let brief {
                    briefResult(brief)
                } else {
                    briefForm
                }
            }
            .background(KeywiTheme.background)
            .navigationTitle("brief.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("action.cancel") { dismiss() }
                }
                if brief != nil {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: brief!.asText) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }

    private var briefForm: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("brief.keyword")
                    .font(.subheadline.weight(.medium))
                TextField("brief.keywordPlaceholder", text: $keyword)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("brief.audience")
                    .font(.subheadline.weight(.medium))
                TextField("brief.audiencePlaceholder", text: $targetAudience)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("brief.contentType")
                    .font(.subheadline.weight(.medium))
                Picker("brief.contentType", selection: $contentType) {
                    ForEach(ContentType.allCases, id: \.self) { type in
                        Text(type.label).tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }

            Button {
                generateBrief()
            } label: {
                HStack {
                    if isGenerating {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "sparkles")
                    }
                    Text("brief.generate")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(KeywiTheme.accent)
            .disabled(keyword.isEmpty || isGenerating)
        }
        .padding()
    }

    private func briefResult(_ brief: ContentBrief) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            headerCard(brief)

            briefSection(title: "brief.outline", items: brief.outline, icon: "list.bullet")
            briefSection(title: "brief.headings", items: brief.headings, icon: "textformat.size")
            briefSection(title: "brief.keywords", items: brief.relatedKeywords, icon: "tag")
            briefSection(title: "brief.questions", items: brief.questions, icon: "questionmark.circle")

            VStack(alignment: .leading, spacing: 8) {
                Label("brief.recommendations", systemImage: "lightbulb.fill")
                    .font(.headline)
                    .foregroundStyle(KeywiTheme.accent)
                Text(brief.recommendations)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .keywiCard()

            Button("brief.regenerate") {
                self.brief = nil
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity)
        }
        .padding()
    }

    private func headerCard(_ brief: ContentBrief) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(brief.title)
                .font(.title3.weight(.bold))
            HStack {
                Label("\(brief.wordCount) words", systemImage: "doc.text")
                Label(brief.contentType, systemImage: "folder")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .keywiCard()
    }

    private func briefSection(title: LocalizedStringKey, items: [String], icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.headline)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top) {
                    Text("•")
                        .foregroundStyle(KeywiTheme.teal)
                    Text(item)
                        .font(.subheadline)
                }
            }
        }
        .keywiCard()
    }

    private func generateBrief() {
        isGenerating = true
        HapticService.impact(.light)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            brief = ContentBrief.generate(
                keyword: keyword,
                audience: targetAudience.isEmpty ? "SEO professionals" : targetAudience,
                type: contentType
            )
            isGenerating = false
            HapticService.success()
        }
    }
}

struct ContentBrief {
    let title: String
    let contentType: String
    let wordCount: Int
    let outline: [String]
    let headings: [String]
    let relatedKeywords: [String]
    let questions: [String]
    let recommendations: String

    var asText: String {
        var text = "# \(title)\n\n"
        text += "## Outline\n" + outline.map { "- \($0)" }.joined(separator: "\n")
        text += "\n\n## Headings\n" + headings.map { "- \($0)" }.joined(separator: "\n")
        text += "\n\n## Related Keywords\n" + relatedKeywords.joined(separator: ", ")
        text += "\n\n## Questions to Answer\n" + questions.map { "- \($0)" }.joined(separator: "\n")
        text += "\n\n## Recommendations\n\(recommendations)"
        return text
    }

    static func generate(keyword: String, audience: String, type: ContentBriefView.ContentType) -> ContentBrief {
        ContentBrief(
            title: "Content Brief: \(keyword.capitalized)",
            contentType: type.rawValue,
            wordCount: type == .guide ? 3000 : 1500,
            outline: [
                "Introduction to \(keyword)",
                "Why \(keyword) matters for \(audience)",
                "Best practices and strategies",
                "Tools and resources",
                "Case studies and examples",
                "Conclusion with CTA"
            ],
            headings: [
                "H1: The Complete Guide to \(keyword.capitalized)",
                "H2: What is \(keyword.capitalized)?",
                "H2: Benefits for \(audience)",
                "H2: Step-by-Step Implementation",
                "H2: Common Mistakes to Avoid",
                "H2: FAQ"
            ],
            relatedKeywords: [
                "\(keyword) tools", "\(keyword) strategy",
                "best \(keyword)", "\(keyword) tips",
                "how to \(keyword)"
            ],
            questions: [
                "What is \(keyword) and why is it important?",
                "How do I get started with \(keyword)?",
                "What are the best \(keyword) tools?",
                "How long does it take to see results?"
            ],
            recommendations: "Focus on E-E-A-T signals, include original data and screenshots, target featured snippets with FAQ schema, and internally link to related pillar content."
        )
    }
}
