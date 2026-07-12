import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0

    private let pages: [(icon: String, titleKey: LocalizedStringKey, messageKey: LocalizedStringKey)] = [
        ("chart.line.uptrend.xyaxis", "onboarding.track.title", "onboarding.track.message"),
        ("lightbulb.fill", "onboarding.research.title", "onboarding.research.message"),
        ("trophy.fill", "onboarding.dominate.title", "onboarding.dominate.message")
    ]

    var body: some View {
        ZStack {
            KeywiTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        onboardingPage(
                            icon: pages[index].icon,
                            title: pages[index].titleKey,
                            message: pages[index].messageKey
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .frame(height: 400)

                Spacer()

                VStack(spacing: 16) {
                    if currentPage == pages.count - 1 {
                        Button {
                            HapticService.success()
                            withAnimation(.spring(duration: 0.5)) {
                                hasCompletedOnboarding = true
                            }
                        } label: {
                            Text("onboarding.getStarted")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(KeywiTheme.accent)
                        .sensoryFeedback(.success, trigger: hasCompletedOnboarding)
                    } else {
                        Button {
                            withAnimation { currentPage += 1 }
                            HapticService.selection()
                        } label: {
                            Text("onboarding.next")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(KeywiTheme.accent)
                    }

                    if currentPage < pages.count - 1 {
                        Button("onboarding.skip") {
                            hasCompletedOnboarding = true
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func onboardingPage(icon: String, title: LocalizedStringKey, message: LocalizedStringKey) -> some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(KeywiTheme.heroGradient)
                    .frame(width: 120, height: 120)
                    .blur(radius: 20)

                Image(systemName: icon)
                    .font(.system(size: 48))
                    .foregroundStyle(KeywiTheme.accentGradient)
                    .symbolEffect(.pulse, options: .repeating)
            }

            VStack(spacing: 8) {
                Text("Keywi")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(KeywiTheme.accentGradient)

                Text(KeywiTheme.tagline)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Text(title)
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)

            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }
}
