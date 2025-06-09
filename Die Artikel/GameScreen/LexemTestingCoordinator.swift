//
//  GameScreenNavController.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.03.2025.
//
import SwiftUI

let CORRECT_DELAY = 0.5 // s

@Observable class LexemTestingCoordinator {
    var selectedGender: Gender?
	var showContinueButton: Bool = false

	func onAnswer(answer: Gender, lexemes: GameLexemes, points: Points) {
		let isCorrectAnswer = answer == lexemes.rightAnswer
		if isCorrectAnswer {
			points.awardPoints()
            animateHighlightAndAdvance(answer: answer, lexemes: lexemes)
		} else{
            selectedGender = answer
			showContinueButton = true
		}
	}
	
	func reset(){
        selectedGender = nil
		showContinueButton = false
	}

    private func animateHighlightAndAdvance(answer: Gender, lexemes: GameLexemes) {
        self.selectedGender = answer
		DispatchQueue.main.asyncAfter(deadline: .now() + CORRECT_DELAY) {
			self.selectedGender = nil
			lexemes.advance()
		}
	}
}
