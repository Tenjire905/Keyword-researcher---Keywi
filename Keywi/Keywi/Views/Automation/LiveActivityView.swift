import SwiftUI

/// Preview and configuration for Live Activities showing real-time ranking updates.
struct LiveActivitySettingsView: View {
    @AppStorage("liveActivityEnabled") private var isEnabled = false
    @State private var showPreview = false

    var body: some View {
        List {
            Section {
                Toggle(isOn: $isEnabled) {
                    Label("liveActivity.enable", systemImage: "livephoto")
                }
                .tint(KeywiTheme.accent)
                .sensoryFeedback(.selection, trigger: isEnabled)
            } footer: {
                Text("liveActivity.footer")
            }

            Section("liveActivity.preview") {
                LiveActivityPreviewCard(
                    keyword: "keyword research tool",
                    position: 3,
                    change: 2,
                    project: "Keywi Blog"
                )
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                Button {
                    showPreview.toggle()
                    HapticService.impact(.medium)
                } label: {
                    Label("liveActivity.simulate", systemImage: "play.circle")
                }
            }

            Section("liveActivity.triggers") {
                Toggle("liveActivity.significantChange", isOn: .constant(true))
                Toggle("liveActivity.targetReached", isOn: .constant(true))
                Toggle("liveActivity.dailyUpdate", isOn: .constant(false))
            }
        }
        .navigationTitle("liveActivity.title")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LiveActivityPreviewCard: View {
    let keyword: String
    let position: Int
    let change: Int
    let project: String

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(KeywiTheme.indigo)
                Text("Keywi")
                    .font(.caption.weight(.bold))
                Spacer()
                Text("Live")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(KeywiTheme.danger)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(keyword)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                    Text(project)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("#\(position)")
                        .font(.title.weight(.bold).monospacedDigit())
                    if change != 0 {
                        HStack(spacing: 2) {
                            Image(systemName: change > 0 ? "arrow.up" : "arrow.down")
                            Text("\(abs(change))")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(change > 0 ? KeywiTheme.success : KeywiTheme.danger)
                    }
                }
            }
            .padding(16)

            ProgressView(value: 0.7)
                .tint(KeywiTheme.teal)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
        }
        .background(.ultraThinMaterial)
        .background(KeywiTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(KeywiTheme.cardBorder, lineWidth: 1)
        )
        .padding()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Live Activity: \(keyword) at position \(position)")
    }
}
