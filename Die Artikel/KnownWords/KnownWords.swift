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
	@State private var reviewAddWordsState: ReviewAddWordState = .init()

	var body: some View {
		VStack {
			if lexemes.isEmpty {
				EmptyState(
					showAddSheet: $showAddSheet,
					onGalleryImportDone: reviewAddWordsState.onGalleryImportDone,
				)
			} else {
				KnownWordsList(lexemes: lexemes)
			}
		}
		.sheet(isPresented: $showAddSheet) {
			AddLexemSheet(
				isPresented: $showAddSheet,
				knownLexemes: lexemes,
				onImportFromGalleryDone: reviewAddWordsState.onGalleryImportDone
			)
		}
		.sheet(isPresented: $reviewAddWordsState.showReviewSheet, onDismiss: reviewAddWordsState.onDismissReview) {
			ReviewAddWords(
				words: reviewAddWordsState.lexemesForReview ?? [],
				isPresented: $reviewAddWordsState.showReviewSheet,
			)
		}
		.sheet(isPresented: $reviewAddWordsState.showImportErrorSheet) {
			ErrorBottomSheet()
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
	@Environment(\.modelContext) private var modelContext

	var body: some View {
		AlphabetScrollView(
			collectionDisplayMode: .asList,
			collection: lexemes,
			sectionHeaderFont: .system(size: 16, weight: .bold),
			sectionHeaderForegroundColor: .accent,
			resultAnchor: .top,
			onDelete: { lexemIndices in
				lexemIndices.forEach { lexemIndex in
					let lexem = lexemes[lexemIndex]
					try? lexem.delete(modelContext: modelContext)
				}
			}
		) { lexem in
			LexemListItem(lexem: lexem, isInitialySaved: true)
		}
	}
}

private struct EmptyState: View {
	@Binding var showAddSheet: Bool
	let onGalleryImportDone: ([Lexem]?) -> Void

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
			GallerySyncView(onImportDone: onGalleryImportDone) { isPresented in
				PrimaryButton("Import", systemIcon: "photo.fill") {
					isPresented.wrappedValue = true
				}
				.padding([.bottom], 8.0)
			}
			Text("OR")
				.foregroundStyle(.gray)
				.font(.system(size: 16))
				.padding([.bottom])
			LabelButton("Add manually", systemIcon: "plus") {
				showAddSheet = true
			}
		}
	}
}
