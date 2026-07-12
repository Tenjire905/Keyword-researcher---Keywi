import SwiftUI
import SwiftData

struct KeywordListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppState.self) private var appState
    @Query(sort: \Keyword.term) private var keywords: [Keyword]
    @State private var searchText = ""
    @State private var showAddSheet = false
    @State private var showBulkImport = false
    @State private var sortOrder: SortOrder = .position
    @State private var filterDevice: SearchDevice?
    @State private var selectedKeyword: Keyword?

    enum SortOrder: String, CaseIterable {
        case position, term, volume, traffic, updated

        var label: LocalizedStringKey {
            switch self {
            case .position: return "sort.position"
            case .term: return "sort.term"
            case .volume: return "sort.volume"
            case .traffic: return "sort.traffic"
            case .updated: return "sort.updated"
            }
        }
    }

    private var filteredKeywords: [Keyword] {
        var result = keywords

        if !searchText.isEmpty {
            result = result.filter { $0.term.localizedCaseInsensitiveContains(searchText) }
        }

        if let device = filterDevice {
            result = result.filter { $0.device == device }
        }

        switch sortOrder {
        case .position:
            result.sort { ($0.currentPosition ?? 999) < ($1.currentPosition ?? 999) }
        case .term:
            result.sort { $0.term < $1.term }
        case .volume:
            result.sort { $0.searchVolume > $1.searchVolume }
        case .traffic:
            result.sort { $0.estimatedTraffic > $1.estimatedTraffic }
        case .updated:
            result.sort { $0.updatedAt > $1.updatedAt }
        }

        return result
    }

    var body: some View {
        NavigationStack {
            Group {
                if keywords.isEmpty {
                    EmptyStateView(
                        icon: "magnifyingglass",
                        title: "keywords.empty.title",
                        message: "keywords.empty.message",
                        actionTitle: "keywords.add"
                    ) {
                        showAddSheet = true
                    }
                } else {
                    keywordList
                }
            }
            .background(KeywiTheme.background)
            .navigationTitle("keywords.title")
            .searchable(text: $searchText, prompt: Text("keywords.search"))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("sort.title", selection: $sortOrder) {
                            ForEach(SortOrder.allCases, id: \.self) { order in
                                Text(order.label).tag(order)
                            }
                        }

                        Divider()

                        Button("filter.allDevices") { filterDevice = nil }
                        ForEach(SearchDevice.allCases) { device in
                            Button {
                                filterDevice = device
                            } label: {
                                Label(device.displayName, systemImage: device.icon)
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showAddSheet = true
                        } label: {
                            Label("keywords.add", systemImage: "plus")
                        }

                        Button {
                            showBulkImport = true
                        } label: {
                            Label("keywords.bulkImport", systemImage: "doc.on.doc")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(KeywiTheme.accent)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddKeywordView()
            }
            .sheet(isPresented: $showBulkImport) {
                BulkImportView()
            }
            .navigationDestination(item: $selectedKeyword) { keyword in
                KeywordDetailView(keyword: keyword)
            }
        }
    }

    private var keywordList: some View {
        List {
            ForEach(filteredKeywords, id: \.id) { keyword in
                Button {
                    selectedKeyword = keyword
                    HapticService.selection()
                } label: {
                    KeywordRow(keyword: keyword)
                }
                .buttonStyle(.plain)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        deleteKeyword(keyword)
                    } label: {
                        Label("action.delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading) {
                    Button {
                        Task { await refreshKeyword(keyword) }
                    } label: {
                        Label("action.refresh", systemImage: "arrow.clockwise")
                    }
                    .tint(KeywiTheme.teal)
                }
                .contextMenu {
                    Button {
                        Task { await refreshKeyword(keyword) }
                    } label: {
                        Label("action.refresh", systemImage: "arrow.clockwise")
                    }

                    if let url = ExportService.exportRankingsCSV(keyword) {
                        ShareLink(item: url) {
                            Label("action.export", systemImage: "square.and.arrow.up")
                        }
                    }

                    Button(role: .destructive) {
                        deleteKeyword(keyword)
                    } label: {
                        Label("action.delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func deleteKeyword(_ keyword: Keyword) {
        HapticService.warning()
        modelContext.delete(keyword)
        try? modelContext.save()
    }

    private func refreshKeyword(_ keyword: Keyword) async {
        let service = TrackingService(modelContext: modelContext)
        try? await service.refreshKeyword(keyword)
        HapticService.success()
    }
}

struct KeywordRow: View {
    let keyword: Keyword

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(keyword.term)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Label(keyword.location, systemImage: "mappin")
                    Label(keyword.device.rawValue.capitalized, systemImage: keyword.device.icon)

                    if keyword.searchVolume > 0 {
                        Text("\(formatVolume(keyword.searchVolume)) vol")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                PositionBadge(
                    position: keyword.currentPosition,
                    trend: keyword.trend,
                    change: keyword.positionChange
                )

                if keyword.isAtTarget {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(KeywiTheme.success)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private func formatVolume(_ volume: Int) -> String {
        volume >= 1000 ? String(format: "%.1fK", Double(volume) / 1000) : "\(volume)"
    }
}
