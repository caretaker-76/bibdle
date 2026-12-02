import SwiftUI

/// Book first (autocomplete), then chapter and verse pickers limited to what exists.
struct GuessInputView: View {
    @Bindable var model: GameViewModel
    @State private var query = ""
    @State private var openPicker: NumberPickerKind?
    @FocusState private var bookFieldFocused: Bool

    private var suggestions: [Book] {
        guard model.selectedBook == nil else { return [] }
        return Array(Books.search(query).prefix(6))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Book", text: $query, prompt: Text("Book").foregroundStyle(Theme.secondaryText))
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .focused($bookFieldFocused)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 14)
                .frame(height: Theme.controlHeight)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
                // Suggestions float above the field: the keyboard covers everything below it.
                // As an overlay they don't push the field down under the keyboard.
                .overlay(alignment: .bottom) {
                    if !suggestions.isEmpty {
                        suggestionList
                            .fixedSize(horizontal: false, vertical: true)
                            .offset(y: -(Theme.controlHeight + 6))
                    }
                }
                .zIndex(1)
                // The model may start with a book filled in (a resumed game whose last guess had it right).
                .onAppear(perform: syncQueryWithModel)
                .onChange(of: query) { _, newValue in
                    // Typing again after picking a book clears the pick.
                    if let selected = model.selectedBook, selected.name != newValue {
                        model.selectBook(nil)
                    }
                }

            if let book = model.selectedBook {
                HStack(spacing: 12) {
                    NumberPickerButton(title: "Chapter", value: model.chapter) {
                        openPicker = .chapter
                    }
                    NumberPickerButton(title: "Verse", value: model.verse) {
                        openPicker = .verse
                    }
                }
                .onChange(of: model.chapter) {
                    model.verse = 1
                }
                .sheet(item: $openPicker) { kind in
                    switch kind {
                    case .chapter:
                        NumberGridSheet(
                            title: book.name,
                            subtitle: "Chapter",
                            numbers: model.chapterRange,
                            selection: $model.chapter
                        )
                    case .verse:
                        NumberGridSheet(
                            title: "\(book.name) \(model.chapter)",
                            subtitle: "Verse",
                            numbers: model.verseRange,
                            selection: $model.verse
                        )
                    }
                }
            }

            Button {
                model.submitGuess()
                syncQueryWithModel()
            } label: {
                Text("Guess")
            }
            .buttonStyle(InkButtonStyle())
            .disabled(!model.canSubmit)
        }
    }
}

private extension GuessInputView {
    /// Shows the model's book in the field: kept after a correct-book guess, blank otherwise.
    func syncQueryWithModel() {
        query = model.selectedBook?.name ?? ""
    }

    /// Best match at the bottom, nearest the field.
    var suggestionList: some View {
        let ordered = Array(suggestions.reversed())
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(ordered.enumerated()), id: \.element.id) { index, book in
                if index > 0 {
                    Rectangle().fill(Theme.faintBorder).frame(height: 1)
                }
                Button {
                    model.selectBook(book)
                    query = book.name
                    bookFieldFocused = false
                } label: {
                    Text(book.name)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(Theme.faintBorder, lineWidth: 1))
        .shadow(color: Theme.ink.opacity(0.15), radius: 8, y: 2)
    }
}

enum NumberPickerKind: Identifiable {
    case chapter, verse
    var id: Self { self }
}

/// Half-width button: a small caps label over the selected number, with a chevron.
struct NumberPickerButton: View {
    let title: String
    let value: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title.uppercased())
                        .font(.caption2.weight(.semibold))
                        .tracking(0.8)
                        .foregroundStyle(Theme.secondaryText)
                    Text("\(value)")
                        .font(.title3.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Theme.ink)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.down")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.secondaryText)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: Theme.controlHeight)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
            .contentShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title) \(value)")
        .accessibilityHint("Opens a list of \(title.lowercased())s")
    }
}

/// A grid of numbered tiles; tapping one selects it and closes the sheet.
struct NumberGridSheet: View {
    let title: String
    let subtitle: String
    let numbers: [Int]
    @Binding var selection: Int
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(numbers, id: \.self) { number in
                        let isSelected = number == selection
                        Button {
                            selection = number
                            dismiss()
                        } label: {
                            Text("\(number)")
                                .font(.body.weight(.semibold).monospacedDigit())
                                .foregroundStyle(isSelected ? Theme.background : Theme.ink)
                                .frame(maxWidth: .infinity, minHeight: 48)
                                .background(
                                    isSelected ? Theme.accent : Theme.card,
                                    in: RoundedRectangle(cornerRadius: 10)
                                )
                                .contentShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(subtitle) \(number)")
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("\(title) · \(subtitle)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("\(title) · \(subtitle)")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.background)
    }
}
