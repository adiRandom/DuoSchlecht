//
//  KnownWords.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 12.03.2025.
//

import AlphabetScrollBar
import SwiftData
import SwiftUI

struct KnownWords: View {
	@Query(Lexem.getAllDescriptor()) var lexemes: [Lexem]
	@State private var showAddSheet: Bool = false
	@State private var searchText: String = ""

	var body: some View {
		VStack {
			if lexemes.isEmpty {
				EmptyState()
			} else {
				KnownWordsList(lexemes: lexemes)
			}
		}
		.sheet(isPresented: $showAddSheet) {
			AddLexemSheet(isPresented: $showAddSheet)
		}
		.toolbar {
			ToolbarItem(placement: .automatic) {
				Button("", systemImage: "plus") {
					self.showAddSheet.toggle()
				}
			}
		}
	}
}

struct KnownWordsList: View {
	let lexemes: [Lexem]

	var body: some View {
		List {
			ForEach(lexemes) { lexem in
				LexemListItem(lexem: lexem)
			}.onDelete { lexem in
				print(lexem)
			}
		}
	}
}

struct LexemListItem: View {
	let lexem: Lexem
	@State private var isExpanded = false

	private func genderText() -> some View {
		var text = ""
		var color: Color = .green

		switch lexem.gender {
		case .Male:
			text = "M"
			color = .blue
		case .Female:
			text = "F"
			color = .pink
		case .Neuter:
			text = "N"
			color = .green
		case .none:
			text = "N"
			color = .green
		}

		return Text(text).font(.system(size: 20)).foregroundStyle(color)
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 2) {
			HStack {
				genderText().padding(.trailing, 8)
				Text(lexem.word)
					.font(.system(size: 20, weight: .semibold))
				Spacer()
				Image(systemName: "chevron.down")
					.rotationEffect(.degrees(isExpanded ? 180 : 0))
					.animation(.easeInOut, value: isExpanded)
			}
			Text(lexem.translations.joined(separator: ", "))
				.font(.system(size: 16))
				.foregroundStyle(.gray)
				.multilineTextAlignment(.leading)
				.lineLimit(isExpanded ? nil : 1)
				.truncationMode(.tail)
				.onTapGesture {
					isExpanded.toggle()
				}
				.animation(.easeInOut, value: isExpanded)
		}
		.padding(.vertical, 4)
	}
}

struct AddLexemSheet: View {
	@Binding var isPresented: Bool
	@State private var searchText: String = ""
	@State private var lexemes: [Lexem] = []

	private let queryDebouncer = Debouncer(delay: 1.0, queue: .global(qos: .userInitiated)) // s

	func debounceQueryLexemes(query: String) {
		if query == ""{
			self.lexemes = []
			return
		}
		
		queryDebouncer.debounce {
			let filtered = await LexemDictionary.shared.query(query: query)
			await MainActor.run {
				self.lexemes = filtered
			}
		}
	}

	var body: some View {
		NavigationStack {
			VStack {
				if lexemes.isEmpty {
					if searchText.isEmpty {
						Text("Start typing to search for a word")
					} else {
						Text("No noun found for your query")
					}
				} else {
					List(lexemes) { lexem in
						LexemListItem(lexem: lexem)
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

private struct EmptyState: View {
	var body: some View {
		VStack(alignment: .center) {
			Image(systemName: "character.book.closed.fill")
				.resizable()
				.aspectRatio(contentMode: .fit)
				.frame(width: 64)
				.foregroundStyle(.accent)
				.padding([.bottom], 16.0)
			Text("No known words yet.")
				.foregroundStyle(.white)
				.font(.system(size: 20, weight: .bold))
				.padding([.bottom], 8.0)
			GallerySyncView { isPresented in
				PrimaryButton("Import", systemIcon: "photo.fill") {
					isPresented.wrappedValue = true
				}
				.padding([.bottom], 8.0)
			}
			Text("OR")
				.foregroundStyle(.gray)
				.font(.system(size: 16))
			LabelButton("Add manually", systemIcon: "plus") {}
		}
	}
}
