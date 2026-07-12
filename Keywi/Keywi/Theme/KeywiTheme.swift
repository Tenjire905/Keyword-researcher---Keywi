import SwiftUI

enum KeywiTheme {
    // MARK: - Brand Colors
    static let indigo = Color(red: 0.388, green: 0.400, blue: 0.945)      // #6366F1
    static let teal = Color(red: 0.078, green: 0.722, blue: 0.651)        // #14B8A6
    static let accent = indigo
    static let success = Color(red: 0.133, green: 0.773, blue: 0.369)   // #22C55E
    static let danger = Color(red: 0.937, green: 0.267, blue: 0.267)    // #EF4444
    static let warning = Color(red: 0.961, green: 0.620, blue: 0.043)   // #F59E0B

    // MARK: - Surfaces
    static let background = Color(red: 0.067, green: 0.071, blue: 0.094)  // #111218
    static let surface = Color(red: 0.102, green: 0.106, blue: 0.133)     // #1A1B22
    static let surfaceElevated = Color(red: 0.141, green: 0.145, blue: 0.180) // #24242E
    static let cardBorder = Color.white.opacity(0.08)

    // MARK: - Gradients
    static let heroGradient = LinearGradient(
        colors: [indigo.opacity(0.6), teal.opacity(0.4)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [surfaceElevated, surface],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentGradient = LinearGradient(
        colors: [indigo, teal],
        startPoint: .leading,
        endPoint: .trailing
    )

    // MARK: - Typography
    static let tagline = "Track. Research. Dominate."

    // MARK: - Layout
    static let cornerRadius: CGFloat = 16
    static let smallCornerRadius: CGFloat = 10
    static let cardPadding: CGFloat = 16
}

// MARK: - View Modifiers

struct GlassCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .background(KeywiTheme.surface.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: KeywiTheme.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: KeywiTheme.cornerRadius, style: .continuous)
                    .stroke(KeywiTheme.cardBorder, lineWidth: 1)
            )
    }
}

struct KeywiCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(KeywiTheme.cardPadding)
            .background(KeywiTheme.surfaceElevated)
            .clipShape(RoundedRectangle(cornerRadius: KeywiTheme.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: KeywiTheme.cornerRadius, style: .continuous)
                    .stroke(KeywiTheme.cardBorder, lineWidth: 1)
            )
    }
}

extension View {
    func glassCard() -> some View {
        modifier(GlassCard())
    }

    func keywiCard() -> some View {
        modifier(KeywiCard())
    }
}
