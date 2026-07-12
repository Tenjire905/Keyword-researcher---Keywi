import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        if sizeClass == .regular {
            iPadLayout
        } else {
            iPhoneLayout
        }
    }

    private var iPhoneLayout: some View {
        @Bindable var state = appState
        return TabView(selection: $state.selectedTab) {
            ForEach(AppState.AppTab.allCases) { tab in
                tabContent(for: tab)
                    .tabItem {
                        Label(tab.titleKey, systemImage: tab.icon)
                    }
                    .tag(tab)
            }
        }
        .sensoryFeedback(.selection, trigger: appState.selectedTab)
    }

    private var iPadLayout: some View {
        @Bindable var state = appState
        return NavigationSplitView {
            List(selection: $state.selectedTab) {
                ForEach(AppState.AppTab.allCases) { tab in
                    Label(tab.titleKey, systemImage: tab.icon)
                        .tag(tab)
                }
            }
            .navigationTitle("Keywi")
            .listStyle(.sidebar)
        } detail: {
            tabContent(for: appState.selectedTab)
        }
        .sensoryFeedback(.selection, trigger: appState.selectedTab)
    }

    @ViewBuilder
    private func tabContent(for tab: AppState.AppTab) -> some View {
        switch tab {
        case .dashboard:
            DashboardView()
        case .keywords:
            KeywordListView()
        case .projects:
            ProjectListView()
        case .research:
            ResearchView()
        case .settings:
            SettingsView()
        }
    }
}
