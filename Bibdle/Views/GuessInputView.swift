import SwiftUI

/// Book first (autocomplete), then chapter and verse pickers limited to what exists.
struct GuessInputView: View {
    @Bindable var model: GameViewModel
    @State private var query = ""
    @FocusState private var bookFieldFocused: Bool

    private var suggestions: [Book] {
        guard model.selectedBook == nil else { return [] }
        return Array(Books.search(query).prefix(6))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Book", text: $query)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .focused($bookFieldFocused)
                .onChange(of: query) { _, newValue in
                    // Typing again after picking a book clears the pick.
                    if let selected = model.selectedBook, selected.name != newValue {
                        model.selectBook(nil)
                    }
                }

            if !suggestions.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(suggestions) { book in
                        Button {
                            model.selectBook(book)
                            query = book.name
                            bookFieldFocused = false
                        } label: {
                            Text(book.name)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Divider()
                    }
                }
                .background(.fill.quaternary, in: RoundedRectangle(cornerRadius: 8))
            }

            if model.selectedBook != nil {
                HStack {
                    Picker("Chapter", selection: $model.chapter) {
                        ForEach(model.chapterRange, id: \.self) { Text("Chapter \($0)").tag($0) }
                    }
                    Picker("Verse", selection: $model.verse) {
                        ForEach(model.verseRange, id: \.self) { Text("Verse \($0)").tag($0) }
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: model.chapter) {
                    model.verse = 1
                }
            }

            Button {
                model.submitGuess()
                query = ""
            } label: {
                Text("Guess")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!model.canSubmit)
        }
    }
}
