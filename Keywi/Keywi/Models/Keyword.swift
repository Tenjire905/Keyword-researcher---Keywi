import Foundation
import SwiftData

enum SearchDevice: String, Codable, CaseIterable, Identifiable {
    case desktop
    case mobile

    var id: String { rawValue }

    var displayName: LocalizedStringKey {
        switch self {
        case .desktop: return "device.desktop"
        case .mobile: return "device.mobile"
        }
    }

    var icon: String {
        switch self {
        case .desktop: return "desktopcomputer"
        case .mobile: return "iphone"
        }
    }
}

enum RankingTrend: String, Codable {
    case up, down, stable, new

    var icon: String {
        switch self {
        case .up: return "arrow.up.circle.fill"
        case .down: return "arrow.down.circle.fill"
        case .stable: return "minus.circle.fill"
        case .new: return "sparkles"
        }
    }

    var colorName: String {
        switch self {
        case .up: return "success"
        case .down: return "danger"
        case .stable: return "secondary"
        case .new: return "accent"
        }
    }
}

@Model
final class Keyword {
    var id: UUID
    var term: String
    var targetPosition: Int
    var location: String
    var deviceRaw: String
    var searchVolume: Int
    var difficulty: Double
    var estimatedTraffic: Int
    var notes: String
    var isTracked: Bool
    var createdAt: Date
    var updatedAt: Date
    var project: Project?
  @Relationship(deleteRule: .cascade, inverse: \RankingRecord.keyword)
    var rankings: [RankingRecord]

    init(
        term: String,
        targetPosition: Int = 10,
        location: String = "Germany",
        device: SearchDevice = .desktop,
        searchVolume: Int = 0,
        difficulty: Double = 0,
        estimatedTraffic: Int = 0,
        notes: String = "",
        project: Project? = nil
    ) {
        self.id = UUID()
        self.term = term
        self.targetPosition = targetPosition
        self.location = location
        self.deviceRaw = device.rawValue
        self.searchVolume = searchVolume
        self.difficulty = difficulty
        self.estimatedTraffic = estimatedTraffic
        self.notes = notes
        self.isTracked = true
        self.createdAt = Date()
        self.updatedAt = Date()
        self.project = project
        self.rankings = []
    }

    var device: SearchDevice {
        get { SearchDevice(rawValue: deviceRaw) ?? .desktop }
        set { deviceRaw = newValue.rawValue }
    }

    var currentPosition: Int? {
        rankings.sorted { $0.date > $1.date }.first?.position
    }

    var previousPosition: Int? {
        let sorted = rankings.sorted { $0.date > $1.date }
        guard sorted.count > 1 else { return nil }
        return sorted[1].position
    }

    var trend: RankingTrend {
        guard let current = currentPosition else { return .new }
        guard let previous = previousPosition else { return .new }
        if current < previous { return .up }
        if current > previous { return .down }
        return .stable
    }

    var positionChange: Int {
        guard let current = currentPosition, let previous = previousPosition else { return 0 }
        return previous - current
    }

    var visibilityScore: Double {
        guard let position = currentPosition, position > 0 else { return 0 }
        let ctr: Double
        switch position {
        case 1: ctr = 0.316
        case 2: ctr = 0.158
        case 3: ctr = 0.097
        case 4...10: ctr = 0.05
        default: ctr = max(0.01, 0.02 - Double(position) * 0.001)
        }
        return ctr * Double(searchVolume) * 100
    }

    var isAtTarget: Bool {
        guard let position = currentPosition else { return false }
        return position <= targetPosition
    }
}
