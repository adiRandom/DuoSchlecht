//
//  KnownWords.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 12.03.2025.
//

import SwiftData
import SwiftUI

enum SortingOrder: String, CaseIterable {
	case alphabetically = "Alphabetically"
	case mostRecentlyAdded = "Most recent"
}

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

	@State var sortingOrder: SortingOrder = .alphabetically
	
	var sortedLexemes: [Lexem] {
		switch sortingOrder {
		case .alphabetically:
			return lexemes.sorted { $0.word < $1.word }
		case .mostRecentlyAdded:
			return lexemes.sorted { ($0.addDate ?? .now) > ($1.addDate ?? .now) }
		}
	}
	
	@Environment(\.modelContext) private var modelContext

	var body: some View {
		VStack(alignment: .leading, spacing: 0) {
			HStack(alignment: .top) {
				Label("Sort by:", systemImage: "")
					.padding([.trailing], 4.0)
					.padding([.leading], 8.0)
					.padding([.bottom], 4.0)

				Menu {
					Button(SortingOrder.alphabetically.rawValue, action: { sortingOrder = .alphabetically })
					Button(SortingOrder.mostRecentlyAdded.rawValue, action: { sortingOrder = .mostRecentlyAdded })
				} label: {
					Label(sortingOrder.rawValue, systemImage: "chevron.down")
						.padding([.bottom], 4.0)
						.cornerRadius(8)
						.labelStyle(TrailingIconLabelStyle())
				}
			}
			.padding(.top, 8.0)
			AlphabetScrollView(
				collectionDisplayMode: .asList,
				collection: sortedLexemes,
				sectionHeaderFont: .system(size: 16, weight: .bold),
				sectionHeaderForegroundColor: .accent,
				resultAnchor: .top,
				onDelete: { lexemIndices in
                					lexemIndices.forEach { lexemIndex in
						let lexem = sortedLexemes[lexemIndex]
						try? lexem.delete(modelContext: modelContext)
					}
				}
			) { lexem in
				LexemListItem(lexem: lexem, isInitialySaved: true)
			}
		}
		
		Spacer()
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
