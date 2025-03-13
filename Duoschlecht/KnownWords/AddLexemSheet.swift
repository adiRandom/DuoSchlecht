//
//  AddLexemSheet.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.03.2025.
//

import SwiftUI

struct AddLexemSheet: View {
	@Binding var isPresented: Bool
	@State private var searchText: String = ""
	@State private var lexemes: [Lexem] = []
	
	private let knownLexemes: [Lexem]
	private let queryDebouncer = Debouncer(delay: 1.0, queue: .global(qos: .userInitiated)) // s
	
	init(isPresented: Binding<Bool>, knownLexemes: [Lexem]){
		self._isPresented = isPresented
		self.knownLexemes = knownLexemes
	}

	func debounceQueryLexemes(query: String) {
		if query == "" {
			lexemes = []
			return
		}

		queryDebouncer.debounce {
			let filtered = await LexemDictionary.shared.query(query: query)
			await MainActor.run {
				self.lexemes = filtered
			}
		}
	}

	private var emptyStateText: String {
		if searchText.isEmpty {
			return "Start typing to search for a word"
		} else {
			return "No noun found for your query"
		}
	}
	
	private func onSelectVideo(){
		isPresented = false
	}
	
	private func showAddButton(_ lexem: Lexem) -> Bool{
		return knownLexemes.contains{$0.word == lexem.word}.not()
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

					GallerySyncView(onSelect: self.onSelectVideo) { isPresented in
						PrimaryButton("Import", systemIcon: "photo.fill") {
							isPresented.wrappedValue = true
						}
						.padding([.bottom], 8.0)
					}
				} else {
					List(lexemes) { lexem in
						LexemListItem(lexem: lexem, showAddButton: showAddButton(lexem))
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
		.onChange(of: searchText) {
			debounceQueryLexemes(query: searchText)
		}
	}
}
