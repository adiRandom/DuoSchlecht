//
//  GameLexemes.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import SwiftData
import SwiftUI

@Observable class GameLexemes: Equatable {
	var testedLexemes: [Lexem]
	var lexemCount: Int {
		testedLexemes.count
	}
	var currentLexemIndex: Int = 0
	var currentLexem: Lexem? {
		if currentLexemIndex >= testedLexemes.count {
			return nil
		}

		return testedLexemes[currentLexemIndex]
	}

	var rightAnswer: Gender {
		let currentLexem = testedLexemes[currentLexemIndex]
		return currentLexem.gender ?? .Neuter
	}

	var finished: Bool {
		return currentLexem == nil
	}

	static func == (lhs: GameLexemes, rhs: GameLexemes) -> Bool {
		return lhs.testedLexemes == rhs.testedLexemes && lhs.currentLexemIndex == rhs.currentLexemIndex
	}

	init(testedLexemes: Int = .max, knownWordsOnly: Bool) {
		if knownWordsOnly {
			let modelContext = DatabaseManager.getModelContext()
			let lexemes = Lexem.getAll(modelContext: modelContext)

			self.testedLexemes = GameLexemes.pickRandomLexemes(
				lexemes: lexemes,
				count: testedLexemes == .max ? lexemes.count : testedLexemes
			)
		} else {
			self.testedLexemes = []
			
			Task{
				let lexemes = await LexemDictionary.shared.getLexemes()
				
				self.testedLexemes = GameLexemes.pickRandomLexemes(
					lexemes: lexemes,
					count: testedLexemes == .max ? lexemes.count : testedLexemes
				)
			}
		}
	}

	private static func pickRandomLexemes(lexemes: [Lexem], count: Int) -> [Lexem] {
		var i = 0
		var picked: [Lexem] = []

		if lexemes.isEmpty {
			return picked
		}

		while i < count {
			let randomLexem = lexemes.randomElement()!
			if picked.isEmpty || picked[i - 1] != randomLexem {
				picked.append(randomLexem)
				i += 1
			}
		}

		return picked
	}

	func advance() {
		currentLexemIndex += 1
	}
}
