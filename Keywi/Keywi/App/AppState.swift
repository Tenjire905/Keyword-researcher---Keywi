import SwiftUI
import Observation

@Observable
final class AppState {
    var selectedTab: AppTab = .dashboard
    var selectedProject: Project?
    var isOfflineMode: Bool = false
    var showAddKeywordSheet: Bool = false
    var searchQuery: String = ""

    enum AppTab: String, CaseIterable, Identifiable {
        case dashboard
        case keywords
        case projects
        case research
        case settings

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .dashboard: return "chart.line.uptrend.xyaxis"
            case .keywords: return "magnifyingglass"
            case .projects: return "folder.fill"
            case .research: return "lightbulb.fill"
            case .settings: return "gearshape.fill"
            }
        }

        var titleKey: LocalizedStringKey {
            switch self {
            case .dashboard: return "tab.dashboard"
            case .keywords: return "tab.keywords"
            case .projects: return "tab.projects"
            case .research: return "tab.research"
            case .settings: return "tab.settings"
            }
        }
    }
}
