//
//  AddLexemSheet.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.03.2025.
//

import SwiftUI

private let EMPTY_STATE = "Search Nouns to Save"
private let NO_RESULT = "No noun found for your saerch"
private let SEARCHING = "Searching..."

struct AddLexemSheet: View {
    @Binding var isPresented: Bool
    @State private var searchText: String = ""
    @State private var lexemes: [Lexem] = []
    @State private var emptyStateText = EMPTY_STATE

    @Environment(\.modelContext) private var modelContext

    private let knownLexemes: [Lexem]

    let onImportFromGalleryDone: ([Lexem]?) -> Void

    init(
        isPresented: Binding<Bool>,
        knownLexemes: [Lexem],
        onImportFromGalleryDone: @escaping ([Lexem]?) -> Void,
    ) {
        self._isPresented = isPresented
        self.knownLexemes = knownLexemes
        self.onImportFromGalleryDone = onImportFromGalleryDone
    }

    func performQuery(query: String) {
        if query == "" {
            lexemes = []
            return
        }

        emptyStateText = SEARCHING

        Task {
            let filtered = await LexemDictionary.shared.query(query: query)

            await MainActor.run {
                self.lexemes = filtered
                self.emptyStateText = filtered.isEmpty ? NO_RESULT : EMPTY_STATE
            }
        }
    }

    private func showAddButton(_ lexem: Lexem) -> Bool {
        return knownLexemes.contains { $0.word == lexem.word }
    }

    private func onDismiss() {
        // Save all newly added words
        try? modelContext.save()
    }

    var body: some View {
        NavigationStack {
            VStack {
                if lexemes.isEmpty {
                    Image(systemName: "magnifyingglass")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 72)
                        .foregroundStyle(.gray)
                        .padding(.bottom)

                    Text(emptyStateText)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.bottom)

                    Text("OR")
                        .font(.system(size: 16))
                        .foregroundStyle(.gray)

                    GallerySyncView(
                        onStartAnalysis: { isPresented = false },
                        onImportDone: onImportFromGalleryDone
                    ) { isPresented in
                        PrimaryButton("Import", systemIcon: "photo.fill") {
                            isPresented.wrappedValue = true
                        }
                        .padding([.bottom], 8.0)
                    }
                } else {
                    List(lexemes) { lexem in
                        LexemListItem(lexem: lexem, isInitialySaved: showAddButton(lexem))
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search")
            .navigationTitle("Add Words")
            .navigationBarItems(
                trailing: Button("Done") {
                    isPresented = false
                }
            )
        }
        .tint(.accent)
        .onSubmit(of: .search) {
            performQuery(query: searchText)
        }
        .onChange(of: isPresented) { _, newValue in
            if newValue.not() {
                onDismiss()
            }
        }
    }
}
