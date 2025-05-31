//
//  GameScreenNavController.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.03.2025.
//
import SwiftUI

let CORRECT_DELAY = 0.75 // s

@Observable class LexemTestingCoordinator {
	var highlightAnswers: Bool = false
	var showContinueButton: Bool = false

	func onAnswer(answer: Gender, lexemes: GameLexemes, points: Points) {
		let isCorrectAnswer = answer == lexemes.rightAnswer
		if isCorrectAnswer {
			points.awardPoints()
			animateHighlightAndAdvance(lexemes)
		} else{
			highlightAnswers = true
			showContinueButton = true
		}
	}
	
	func reset(){
		highlightAnswers = false
		showContinueButton = false
	}

	private func animateHighlightAndAdvance(_ lexemes: GameLexemes) {
		highlightAnswers = true
		DispatchQueue.main.asyncAfter(deadline: .now() + CORRECT_DELAY) {
			self.highlightAnswers = false
			lexemes.advance()
		}
	}
}
