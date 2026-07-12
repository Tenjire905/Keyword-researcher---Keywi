import WidgetKit
import SwiftUI

struct KeywiWidgetEntry: TimelineEntry {
    let date: Date
    let topKeywords: [(term: String, position: Int, change: Int)]
    let avgPosition: Double
    let visibilityScore: Double
}

struct KeywiWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> KeywiWidgetEntry {
        KeywiWidgetEntry(
            date: Date(),
            topKeywords: [
                ("keyword research tool", 3, 2),
                ("seo ranking tracker", 7, -1),
                ("content marketing", 15, 3)
            ],
            avgPosition: 8.3,
            visibilityScore: 72.5
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (KeywiWidgetEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<KeywiWidgetEntry>) -> Void) {
        let entry = placeholder(in: context)
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 6, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct KeywiWidgetView: View {
    let entry: KeywiWidgetEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidget
        case .systemMedium:
            mediumWidget
        default:
            smallWidget
        }
    }

    private var smallWidget: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(.indigo)
                Text("Keywi")
                    .font(.headline)
            }

            Spacer()

            Text(String(format: "%.1f", entry.avgPosition))
                .font(.largeTitle.weight(.bold).monospacedDigit())
            Text("Avg. Position")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumWidget: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(.indigo)
                Text("Keywi")
                    .font(.headline)
                Spacer()
                Text(String(format: "Vis: %.0f", entry.visibilityScore))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.teal)
            }

            ForEach(entry.topKeywords, id: \.term) { keyword in
                HStack {
                    Text(keyword.term)
                        .font(.caption)
                        .lineLimit(1)
                    Spacer()
                    Text("#\(keyword.position)")
                        .font(.caption.weight(.bold).monospacedDigit())
                    if keyword.change != 0 {
                        Image(systemName: keyword.change > 0 ? "arrow.up" : "arrow.down")
                            .font(.caption2)
                            .foregroundStyle(keyword.change > 0 ? .green : .red)
                    }
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct KeywiWidget: Widget {
    let kind: String = "KeywiWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: KeywiWidgetProvider()) { entry in
            KeywiWidgetView(entry: entry)
        }
        .configurationDisplayName("Keywi Rankings")
        .description("Track your top keyword rankings at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct KeywiWidgetBundle: WidgetBundle {
    var body: some Widget {
        KeywiWidget()
    }
}
