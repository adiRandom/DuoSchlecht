//
//  ReviewAddWordsViewModel.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 12.05.2025.
//

import SwiftData
import Foundation

@Observable
class ReviewAddWordsViewModel {
	var words: [Lexem] = []
	var includedWords: [Lexem] = []

	init(words: [Lexem]) {
		self.words = words
		self.includedWords = words
	}

	func onPress(lexem: Lexem, include: Bool) {
		if include {
			includedWords.append(lexem)
		} else {
			includedWords.removeAll(where: { $0 == lexem })
		}
	}

	func onSave(modelContext: ModelContext) {
		UserDefaultsWrapper.lastSyncTime = Date()
		
		try? includedWords.save(modelContext: modelContext)
	}
}
