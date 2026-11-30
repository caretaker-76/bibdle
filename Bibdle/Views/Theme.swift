import SwiftUI

/// Every color in the app ("illuminated manuscript"). Each one is an asset-catalog color
/// with light and dark versions; views read colors only from here.
enum Theme {
    /// Parchment page background.
    static let background = Color("ThemeBackground")
    /// Card and input fill.
    static let card = Color("ThemeCard")
    /// Main text (ink).
    static let ink = Color("ThemeInk")
    static let secondaryText = Color("ThemeSecondaryText")
    /// Gold. Also the app-wide tint and the asset catalog's AccentColor.
    static let accent = Color("AccentColor")
    /// Text and arrows on correct / wrong cells.
    static let cellText = Color("ThemeCellText")
    /// Outline for placeholder cells and other faint dividers.
    static let faintBorder = secondaryText.opacity(0.3)
    /// Dims the game behind the side menu (used at partial opacity).
    static let scrim = Color("ThemeScrim")

    static let correct = Color("ThemeCorrect")
    static let wrong = Color("ThemeWrong")
    static let correctHighContrast = Color("ThemeCorrectHighContrast")
    static let wrongHighContrast = Color("ThemeWrongHighContrast")

    /// `@AppStorage` key for the high-contrast cell colors setting.
    static let highContrastKey = "highContrastColors"

    /// The one place feedback cell colors come from.
    static func cellColor(for result: CellResult, highContrast: Bool) -> Color {
        switch (result.isCorrect, highContrast) {
        case (true, false): correct
        case (false, false): wrong
        case (true, true): correctHighContrast
        case (false, true): wrongHighContrast
        }
    }

    /// Shared size for the book field, pickers and Guess button.
    static let controlHeight: CGFloat = 52
    static let cornerRadius: CGFloat = 12
}

/// Full-width ink-filled button with a parchment label; dimmed when disabled.
struct InkButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.background)
            .frame(maxWidth: .infinity, minHeight: Theme.controlHeight)
            .background(Theme.ink, in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.35)
    }
}

/// Gold-outlined secondary button.
struct GoldOutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.accent)
            .frame(maxWidth: .infinity, minHeight: 44)
            .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(Theme.accent, lineWidth: 1.5))
            .contentShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
