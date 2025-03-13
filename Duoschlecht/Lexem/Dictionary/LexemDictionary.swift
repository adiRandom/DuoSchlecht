//
//  LexemDictionary.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.03.2025.
//

actor LexemDictionary {
	static let shared = LexemDictionary()
	private var lexemes: [Lexem] = []
	
	private init() {}
	
	func load(){
		Task {
			let lexemes = LexemDictionary.load()
			self.setLexemes(lexemes)
		}
	}
	
	private func setLexemes(_ lexemes: [Lexem]) {
		self.lexemes = lexemes
	}
	
	func query(query: String) -> [Lexem] {
		return lexemes.filter { lexem in
			lexem.word.lowercased().contains(query.lowercased())
		}.sorted{$0.word < $1.word}
	}
	
	func getForWord(_ word: String) -> [Lexem] {
		return lexemes.filter { $0.word.lowercased() == word.lowercased() }
	}
}
