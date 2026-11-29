import SwiftUI

struct VerseCardView: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text.isEmpty ? "…" : "\u{201C}\(text)\u{201D}")
                .font(.system(.title3, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            Text("ASV")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.fill.tertiary, in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    VerseCardView(text: "In the beginning God created the heavens and the earth.")
        .padding()
}
