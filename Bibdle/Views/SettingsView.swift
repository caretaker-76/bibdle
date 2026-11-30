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
            }
            .scrollContentBackground(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Theme.background.ignoresSafeArea())
    }
}

#Preview {
    SettingsView()
}
