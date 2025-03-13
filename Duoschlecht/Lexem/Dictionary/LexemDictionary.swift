//
//  LexemDictionary.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.03.2025.
//

import Combine

actor LexemDictionary {
	static let shared = LexemDictionary()
	private var lexemes = CurrentValueSubject<[Lexem], Never>([])
	
	private init() {}
	
	func load() {
		Task {
			let lexemes = LexemDictionary.load()
			self.setLexemes(lexemes)
		}
	}
	
	private func setLexemes(_ lexemes: [Lexem]) {
		self.lexemes.value = lexemes
	}
	
	private func getLexemes() async -> [Lexem] {
		return await lexemes.values.first { $0.isEmpty.not() } ?? []
	}
	
	func query(query: String) async -> [Lexem] {
		return (await getLexemes()).filter { lexem in
			lexem.word.lowercased().contains(query.lowercased())
		}.sorted { $0.word < $1.word }
	}
	
	func getForWord(_ word: String) async -> [Lexem] {
		return (await getLexemes()).filter { $0.word.lowercased() == word.lowercased() }
	}
}
