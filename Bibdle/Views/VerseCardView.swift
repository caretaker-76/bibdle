import SwiftUI

struct VerseCardView: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text.isEmpty ? "…" : "\u{201C}\(text)\u{201D}")
                .font(.system(.title3, design: .serif))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("ASV")
                .font(.caption)
                .foregroundStyle(Theme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .padding(.top, 8)
        .background(alignment: .topLeading) {
            // Decorative opening quote, behind the start of the verse.
            Text("\u{201C}")
                .font(.system(size: 120, weight: .bold, design: .serif))
                .foregroundStyle(Theme.accent.opacity(0.15))
                .offset(x: 4, y: -20)
                .accessibilityHidden(true)
        }
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
    }
}

#Preview {
    VerseCardView(text: "In the beginning God created the heavens and the earth.")
        .padding()
}
