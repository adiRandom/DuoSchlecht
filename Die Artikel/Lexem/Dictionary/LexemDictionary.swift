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
	
	func getLexemes() async -> [Lexem] {
		return await lexemes.values.first { $0.isEmpty.not() } ?? []
	}
	
	func query(query: String) async -> [Lexem] {
		return (await getLexemes()).filter { lexem in
			lexem.word.lowercased().contains(query.lowercased())
		}.sorted { sortQuery(query: query, lexemA: $0, lexemB: $1) }
	}
	
	private func sortQuery(query: String, lexemA: Lexem, lexemB: Lexem) -> Bool {
		if lexemA.word == query {
			return true
		}
		
		if lexemB.word == query {
			return false
		}
		
		if lexemA.word.starts(with: query) && lexemB.word.starts(with: query).not() {
			return true
		}
		
		if lexemB.word.starts(with: query) && lexemA.word.starts(with: query).not() {
			return false
		}
		
		return lexemA.word < lexemB.word
	}
	
	func getForWord(_ word: String) async -> [Lexem] {
		return (await getLexemes()).filter { $0.word.lowercased() == word.lowercased() }
	}
}
