import SwiftUI

/// Opened from the hamburger button on both tabs.
struct SettingsView: View {
    @AppStorage(Theme.highContrastKey) private var highContrastColors = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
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
            .background(Theme.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationBackground(Theme.background)
    }
}

#Preview {
    SettingsView()
}
