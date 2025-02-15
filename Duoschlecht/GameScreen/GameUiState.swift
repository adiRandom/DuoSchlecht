//
//  GameLexemes.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import datalib
import SwiftData
import SwiftUI

@Observable class GameUiState: Equatable {
	let testedLexemes: [Lexem]
	var currentLexemIndex: Int = 0
	var correctAnswers: Int = 0
	var highlightCorrectAnswer: Bool = false
	var currentLexem: Lexem? {
		if currentLexemIndex >= testedLexemes.count {
			return nil
		}

		return testedLexemes[currentLexemIndex]
	}

	var isRightAnswer: [Gender: Bool] {
		let currentLexem = testedLexemes[currentLexemIndex]
		return [
			.Male: currentLexem.gender == .Male,
			.Female: currentLexem.gender == .Female,
			.Neuter: currentLexem.gender == .Neuter,
		]
	}

	var finished: Bool {
		return currentLexem == nil
	}

	static func == (lhs: GameUiState, rhs: GameUiState) -> Bool {
		return lhs.testedLexemes == rhs.testedLexemes && lhs.currentLexemIndex == rhs.currentLexemIndex && lhs.correctAnswers == rhs.correctAnswers && lhs.highlightCorrectAnswer == rhs.highlightCorrectAnswer
	}

	init(testedLexemes: [Lexem]) {
		self.testedLexemes = testedLexemes
	}

	init() {
		self.testedLexemes = []
	}

	func testAnswer(gender: Gender) -> Bool {
		if testedLexemes[currentLexemIndex].gender == gender {
			correctAnswers += 1
		} else {
			highlightCorrectAnswer = true
		}

		DispatchQueue.main.asyncAfter(deadline: .now() + ANSWER_DELAY) {
			self.highlightCorrectAnswer = false
			self.currentLexemIndex += 1
		}

		return testedLexemes[currentLexemIndex].gender == gender
	}

	private func mapTimeToPoints(elapsedTime: Int) -> Int {
		if elapsedTime < 500 {
			return 1000
		} else if elapsedTime < 1000 {
			return 800
		} else if elapsedTime < 2000 {
			return 500
		} else if elapsedTime < 5000 {
			return 300
		} else if elapsedTime < 1000 {
			return 200
		} else {
			return 100
		}
	}
}
