//
//  ShowReviewAddWordsCoordinator.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 12.05.2025.
//
import SwiftUI

@Observable
class ReviewAddWordState {
	var lexemesForReview: [Lexem]?
	var showReviewSheet: Bool = false
	var showImportErrorSheet: Bool = false

	func onGalleryImportDone(_ lexemes: [Lexem]?) {
		if lexemes == nil {
			showImportErrorSheet = true
			return
		}

		lexemesForReview = lexemes
		showReviewSheet = true
	}

	func onDismissReview() {
		showReviewSheet = false
		lexemesForReview = nil
	}
}
