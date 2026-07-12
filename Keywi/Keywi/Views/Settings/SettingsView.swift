import SwiftUI
import SwiftData

struct SettingsView: View {
    @AppStorage("serpApiKey") private var serpApiKey = ""
    @AppStorage("defaultLocation") private var defaultLocation = "Germany"
    @AppStorage("defaultDevice") private var defaultDevice = SearchDevice.desktop.rawValue
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    @AppStorage("dailyReportEnabled") private var dailyReportEnabled = false
    @AppStorage("offlineMode") private var offlineMode = false
    @AppStorage("useSerpApi") private var useSerpApi = false
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            List {
                generalSection
                apiSection
                trackingSection
                notificationsSection
                dataSection
                aboutSection
            }
            .navigationTitle("settings.title")
            .scrollContentBackground(.hidden)
            .background(KeywiTheme.background)
        }
    }

    private var generalSection: some View {
        Section("settings.general") {
            HStack {
                Image(systemName: "globe")
                    .foregroundStyle(KeywiTheme.accent)
                TextField("settings.defaultLocation", text: $defaultLocation)
            }

            Picker("settings.defaultDevice", selection: $defaultDevice) {
                ForEach(SearchDevice.allCases) { device in
                    Label(device.displayName, systemImage: device.icon).tag(device.rawValue)
                }
            }

            Toggle(isOn: $offlineMode) {
                Label("settings.offlineMode", systemImage: "wifi.slash")
            }
            .tint(KeywiTheme.accent)
        }
    }

    private var apiSection: some View {
        Section {
            Toggle(isOn: $useSerpApi) {
                Label("settings.useSerpApi", systemImage: "network")
            }
            .tint(KeywiTheme.accent)

            if useSerpApi {
                SecureField("settings.serpApiKey", text: $serpApiKey)
                    .textContentType(.password)

                Link(destination: URL(string: "https://serpapi.com")!) {
                    Label("settings.getApiKey", systemImage: "link")
                }
            }
        } header: {
            Text("settings.api")
        } footer: {
            Text("settings.apiFooter")
        }
    }

    private var trackingSection: some View {
        Section("settings.tracking") {
            NavigationLink {
                TrackingSettingsView()
            } label: {
                Label("settings.trackingSchedule", systemImage: "clock.arrow.circlepath")
            }

            NavigationLink {
                LocalSEOSettingsView()
            } label: {
                Label("settings.localSEO", systemImage: "mappin.and.ellipse")
            }
        }
    }

    private var notificationsSection: some View {
        Section("settings.notifications") {
            Toggle(isOn: $notificationsEnabled) {
                Label("settings.pushNotifications", systemImage: "bell.badge")
            }
            .tint(KeywiTheme.accent)

            Toggle(isOn: $dailyReportEnabled) {
                Label("settings.dailyReport", systemImage: "doc.text")
            }
            .tint(KeywiTheme.accent)
            .disabled(!notificationsEnabled)

            NavigationLink {
                LiveActivitySettingsView()
            } label: {
                Label("liveActivity.title", systemImage: "livephoto")
            }
        }
    }

    private var dataSection: some View {
        Section("settings.data") {
            NavigationLink {
                ReportsView()
            } label: {
                Label("reports.title", systemImage: "doc.richtext")
            }

            NavigationLink {
                ExportDataView()
            } label: {
                Label("settings.export", systemImage: "square.and.arrow.up")
            }

            Button(role: .destructive) {
                clearAllData()
            } label: {
                Label("settings.clearData", systemImage: "trash")
            }
        }
    }

    private var aboutSection: some View {
        Section("settings.about") {
            HStack {
                Text("settings.version")
                Spacer()
                Text("1.0.0")
                    .foregroundStyle(.secondary)
            }

            Link(destination: URL(string: "https://keywi.app/privacy")!) {
                Label("settings.privacy", systemImage: "hand.raised")
            }

            Link(destination: URL(string: "https://keywi.app/terms")!) {
                Label("settings.terms", systemImage: "doc.plaintext")
            }
        }
    }

    private func clearAllData() {
        HapticService.warning()
        try? modelContext.delete(model: Keyword.self)
        try? modelContext.delete(model: Project.self)
        try? modelContext.delete(model: RankingRecord.self)
        try? modelContext.delete(model: Competitor.self)
        try? modelContext.delete(model: Tag.self)
        try? modelContext.delete(model: ResearchIdea.self)
        try? modelContext.save()
        DataSeeder.seedMockData(context: modelContext)
    }
}

struct TrackingSettingsView: View {
    @AppStorage("trackingFrequency") private var frequency = "daily"
    @AppStorage("trackDesktop") private var trackDesktop = true
    @AppStorage("trackMobile") private var trackMobile = true

    var body: some View {
        List {
            Section("settings.tracking.frequency") {
                Picker("settings.tracking.frequency", selection: $frequency) {
                    Text("settings.tracking.daily").tag("daily")
                    Text("settings.tracking.weekly").tag("weekly")
                }
                .pickerStyle(.segmented)
            }

            Section("settings.tracking.devices") {
                Toggle("device.desktop", isOn: $trackDesktop)
                Toggle("device.mobile", isOn: $trackMobile)
            }
        }
        .navigationTitle("settings.trackingSchedule")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LocalSEOSettingsView: View {
    @AppStorage("localSEOLocation") private var location = "Berlin, Germany"
    @AppStorage("localSEORadius") private var radius = 25.0

    var body: some View {
        List {
            Section("settings.localSEO.location") {
                TextField("settings.localSEO.locationPlaceholder", text: $location)
            }

            Section("settings.localSEO.radius") {
                Slider(value: $radius, in: 5...100, step: 5) {
                    Text("settings.localSEO.radius")
                }
                Text("settings.localSEO.radiusValue \(Int(radius))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("settings.localSEO")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ExportDataView: View {
    @Query private var keywords: [Keyword]
    @Query private var projects: [Project]

    var body: some View {
        List {
            Section("settings.export.keywords") {
                if let url = ExportService.exportKeywordsCSV(keywords) {
                    ShareLink(item: url) {
                        Label("settings.export.csv", systemImage: "doc.text")
                    }
                }
            }

            Section("settings.export.projects") {
                ForEach(projects, id: \.id) { project in
                    if let url = ExportService.exportProjectReport(project) {
                        ShareLink(item: url) {
                            Label(project.name, systemImage: "doc.richtext")
                        }
                    }
                }
            }
        }
        .navigationTitle("settings.export")
        .navigationBarTitleDisplayMode(.inline)
    }
}
