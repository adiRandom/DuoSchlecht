//
//  ReviewAddWords.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 12.05.2025.
//

import SwiftUI

struct ReviewAddWords: View {
	@State var viewModel: ReviewAddWordsViewModel
	@Environment(\.modelContext) var modelContext
	@Binding var isPresented: Bool

	init(words: [Lexem], isPresented: Binding<Bool>) {
		_viewModel = State(initialValue: ReviewAddWordsViewModel(words: words))
		self._isPresented = isPresented
	}

	var body: some View {
		NavigationStack {
			List {
				ForEach(viewModel.words) { lexem in
					ReviewWordCell(
						lexem: lexem,
						isIncluded: viewModel.includedWords.contains {
							$0 == lexem
						}
					) { include in
						viewModel.onPress(lexem: lexem, include: include)
					}
				}
			}

			PrimaryButton("Save \(viewModel.includedWords.count) Words") {
				viewModel.onSave(modelContext: modelContext)
				isPresented.toggle()
			}.disabled(viewModel.includedWords.isEmpty)

				.navigationTitle("Review New Words")
				.toolbar {
					ToolbarItem(placement: .topBarTrailing) {
						Button("Cancel") {
							isPresented.toggle()
						}
					}
				}
		}
	}
}
