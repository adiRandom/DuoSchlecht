//
//  GameLexemes.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import SwiftData
import SwiftUI

private let infiniteThreshold = 5
private let maxWordsTested = 1_000_000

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

	private let isInfinite: Bool
	private let knownWordsOnly: Bool

	static func == (lhs: GameLexemes, rhs: GameLexemes) -> Bool {
		return lhs.testedLexemes == rhs.testedLexemes && lhs.currentLexemIndex == rhs.currentLexemIndex
	}

	init(testedLexemes: Int = .max, knownWordsOnly: Bool) {
		isInfinite = testedLexemes == .max
		self.knownWordsOnly = knownWordsOnly

		self.testedLexemes = []
		Task {
			if knownWordsOnly {
				self.testedLexemes = await GameLexemes.getTestedLexemes(testedLexemes: testedLexemes)
			} else {
				self.testedLexemes = await GameLexemes.getTestedLexemesAllWords(testedLexemes: testedLexemes)
			}
		}
	}

	private static func getTestedLexemes(testedLexemes: Int = .max) async -> [Lexem] {
		let modelContext = DatabaseManager.getModelContext()
		let lexemes = await Lexem.getAll(modelContext: modelContext)

		return GameLexemes.pickRandomLexemes(
			lexemes: lexemes,
			count: testedLexemes == .max ? lexemes.count : testedLexemes
		)
	}

	private static func getTestedLexemesAllWords(testedLexemes: Int = .max) async -> [Lexem] {
		let lexemes = await LexemDictionary.shared.getLexemes()

		return GameLexemes.pickRandomLexemes(
			lexemes: lexemes,
			count: testedLexemes == .max ? lexemes.count : testedLexemes
		)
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
		handleInfiniteReload()
	}

	private func handleInfiniteReload() {
		if isInfinite.not() {
			return
		}

		if testedLexemes.count - currentLexemIndex <= infiniteThreshold &&
			testedLexemes.count <= maxWordsTested
		{
			Task {
				let newLexemes = knownWordsOnly ?
					await GameLexemes.getTestedLexemes(testedLexemes: .max) :
					await GameLexemes.getTestedLexemesAllWords(testedLexemes: .max)

				testedLexemes.append(contentsOf: newLexemes)
			}
		}
	}
}
