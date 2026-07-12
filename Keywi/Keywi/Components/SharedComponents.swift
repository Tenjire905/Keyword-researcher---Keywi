import SwiftUI

struct TrendColor {
    static func forTrend(_ trend: RankingTrend) -> Color {
        switch trend {
        case .up: return KeywiTheme.success
        case .down: return KeywiTheme.danger
        case .stable: return .secondary
        case .new: return KeywiTheme.teal
        }
    }

    static func forPositionChange(_ change: Int) -> Color {
        if change > 0 { return KeywiTheme.success }
        if change < 0 { return KeywiTheme.danger }
        return .secondary
    }
}

struct DifficultyBadge: View {
    let difficulty: Double

    private var label: String {
        switch difficulty {
        case 0..<30: return String(localized: "difficulty.easy")
        case 30..<60: return String(localized: "difficulty.medium")
        case 60..<80: return String(localized: "difficulty.hard")
        default: return String(localized: "difficulty.veryHard")
        }
    }

    private var color: Color {
        switch difficulty {
        case 0..<30: return KeywiTheme.success
        case 30..<60: return KeywiTheme.warning
        case 60..<80: return Color.orange
        default: return KeywiTheme.danger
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
            .accessibilityLabel("\(String(localized: "accessibility.difficulty")): \(label)")
    }
}

struct PositionBadge: View {
    let position: Int?
    let trend: RankingTrend
    let change: Int

    var body: some View {
        HStack(spacing: 4) {
            if let position {
                Text("#\(position)")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(.primary)
            } else {
                Text("—")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }

            if change != 0 {
                HStack(spacing: 2) {
                    Image(systemName: trend.icon)
                        .font(.caption2)
                    Text("\(abs(change))")
                        .font(.caption2.weight(.semibold).monospacedDigit())
                }
                .foregroundStyle(TrendColor.forTrend(trend))
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(positionAccessibilityLabel)
    }

    private var positionAccessibilityLabel: String {
        guard let position else {
            return String(localized: "accessibility.noRanking")
        }
        var label = String(localized: "accessibility.position \(position)")
        if change != 0 {
            let direction = change > 0
                ? String(localized: "accessibility.improved")
                : String(localized: "accessibility.declined")
            label += ", \(direction) \(abs(change))"
        }
        return label
    }
}

struct MetricCard: View {
    let title: LocalizedStringKey
    let value: String
    let subtitle: LocalizedStringKey?
    let icon: String
    let trend: Double?

    init(
        title: LocalizedStringKey,
        value: String,
        subtitle: LocalizedStringKey? = nil,
        icon: String,
        trend: Double? = nil
    ) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.trend = trend
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundStyle(KeywiTheme.accent)
                Spacer()
                if let trend {
                    HStack(spacing: 2) {
                        Image(systemName: trend >= 0 ? "arrow.up.right" : "arrow.down.right")
                        Text(String(format: "%.1f%%", abs(trend)))
                    }
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(trend >= 0 ? KeywiTheme.success : KeywiTheme.danger)
                }
            }

            Text(value)
                .font(.title2.weight(.bold).monospacedDigit())
                .contentTransition(.numericText())

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            if let subtitle {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .keywiCard()
        .accessibilityElement(children: .combine)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    var actionTitle: LocalizedStringKey?
    var action: (() -> Void)?

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: icon)
        } description: {
            Text(message)
        } actions: {
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .tint(KeywiTheme.accent)
            }
        }
        .padding()
    }
}

struct LoadingView: View {
    var body: some View {
        ProgressView()
            .controlSize(.large)
            .tint(KeywiTheme.accent)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
