import SwiftUI
import Charts

struct RankingTrendChart: View {
    let keywords: [Keyword]
    let days: Int

    private var chartData: [ChartDataPoint] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()

        var dailyAverages: [Date: [Int]] = [:]

        for keyword in keywords {
            for record in keyword.rankings where record.date >= startDate {
                let day = calendar.startOfDay(for: record.date)
                dailyAverages[day, default: []].append(record.position)
            }
        }

        return dailyAverages
            .map { date, positions in
                ChartDataPoint(
                    date: date,
                    value: Double(positions.reduce(0, +)) / Double(positions.count)
                )
            }
            .sorted { $0.date < $1.date }
    }

    var body: some View {
        if chartData.isEmpty {
            ContentUnavailableView(
                "chart.noData",
                systemImage: "chart.line.uptrend.xyaxis",
                description: Text("chart.noDataMessage")
            )
            .frame(height: 200)
        } else {
            Chart(chartData) { point in
                AreaMark(
                    x: .value("Date", point.date),
                    y: .value("Position", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [KeywiTheme.indigo.opacity(0.3), KeywiTheme.teal.opacity(0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Position", point.value)
                )
                .foregroundStyle(KeywiTheme.accentGradient)
                .lineStyle(StrokeStyle(lineWidth: 2))
                .interpolationMethod(.catmullRom)
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel {
                        if let pos = value.as(Double.self) {
                            Text("#\(Int(pos))")
                                .font(.caption2)
                        }
                    }
                    AxisGridLine()
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: max(1, days / 5))) { value in
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                }
            }
            .accessibilityLabel(String(localized: "accessibility.rankingChart"))
            .accessibilityChartDescriptor(self)
        }
    }
}

struct ChartDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

extension RankingTrendChart: AXChartDescriptorRepresentable {
    func makeChartDescriptor() -> AXChartDescriptor {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short

        let xAxis = AXDataAxisDescriptor(
            title: String(localized: "chart.axis.date"),
            range: chartData.first?.date...chartData.last?.date ?? Date()...Date(),
            gridlinePositions: chartData.map(\.date)
        ) { date in
            dateFormatter.string(from: date)
        }

        let positions = chartData.map(\.value)
        let yAxis = AXDataAxisDescriptor(
            title: String(localized: "chart.axis.position"),
            range: (positions.min() ?? 0)...(positions.max() ?? 50),
            gridlinePositions: []
        ) { value in
            "#\(Int(value))"
        }

        let series = AXDataSeriesDescriptor(
            name: String(localized: "chart.series.avgPosition"),
            isContinuous: true,
            dataPoints: chartData.map { point in
                AXDataPoint(x: point.date, y: point.value, label: nil)
            }
        )

        return AXChartDescriptor(
            title: String(localized: "dashboard.rankingTrend"),
            summary: String(localized: "accessibility.chartSummary"),
            xAxis: xAxis,
            yAxis: yAxis,
            additionalAxes: [],
            series: [series]
        )
    }
}

struct KeywordComparisonChart: View {
    let keywords: [Keyword]

    var body: some View {
        Chart(keywords, id: \.id) { keyword in
            BarMark(
                x: .value("Keyword", keyword.term),
                y: .value("Position", keyword.currentPosition ?? 50)
            )
            .foregroundStyle(by: .value("Keyword", keyword.term))
            .cornerRadius(4)
        }
        .chartForegroundStyleScale(range: [
            KeywiTheme.indigo, KeywiTheme.teal, KeywiTheme.success,
            KeywiTheme.warning, KeywiTheme.danger
        ])
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                AxisValueLabel {
                    if let pos = value.as(Int.self) {
                        Text("#\(pos)")
                    }
                }
            }
        }
        .frame(height: 200)
    }
}

struct VisibilityHeatmap: View {
    let keywords: [Keyword]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 4) {
            ForEach(keywords.prefix(28), id: \.id) { keyword in
                let score = keyword.visibilityScore
                let intensity = min(1.0, score / 1000.0)

                RoundedRectangle(cornerRadius: 4)
                    .fill(KeywiTheme.teal.opacity(intensity))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay {
                        if let pos = keyword.currentPosition {
                            Text("\(pos)")
                                .font(.system(size: 8, weight: .bold).monospacedDigit())
                                .foregroundStyle(intensity > 0.5 ? .white : .primary)
                        }
                    }
                    .accessibilityLabel("\(keyword.term): \(String(localized: "accessibility.position \(keyword.currentPosition ?? 0)"))")
            }
        }
    }
}
