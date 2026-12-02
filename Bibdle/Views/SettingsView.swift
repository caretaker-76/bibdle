import SwiftUI

/// The side menu's contents, opened from the hamburger button or a swipe from the left edge.
struct SettingsView: View {
    var onClose: () -> Void = {}
    @AppStorage(Theme.highContrastKey) private var highContrastColors = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Settings")
                    .font(.system(.title2, design: .serif).weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Close")
            }
            .padding(.leading, 20)
            .padding(.trailing, 8)
            .padding(.top, 8)

            Form {
                Section {
                    Toggle("High contrast colors", isOn: $highContrastColors)
                        .foregroundStyle(Theme.ink)
                        .listRowBackground(Theme.card)
                } footer: {
                    Text("Correct cells turn blue and wrong cells orange. Arrows stay the same.")
                        .foregroundStyle(Theme.secondaryText)
                }

                Section {
                    linkRow("Support", systemImage: "questionmark.bubble", url: AppLinks.support)
                    linkRow("Privacy Policy", systemImage: "hand.raised", url: AppLinks.privacyPolicy)
                }
            }
            .scrollContentBackground(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Theme.background.ignoresSafeArea())
    }

    /// A row that opens a web page in Safari, with an outward arrow to show it leaves the app.
    private func linkRow(_ title: String, systemImage: String, url: URL) -> some View {
        Link(destination: url) {
            HStack {
                Label(title, systemImage: systemImage)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.secondaryText)
                    .accessibilityHidden(true)
            }
        }
        .listRowBackground(Theme.card)
        .accessibilityHint("Opens in Safari")
    }
}

#Preview {
    SettingsView()
}
