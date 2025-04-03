//
//  Query.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.03.2025.
//

import DuolingoApi
import SwiftData
import UIKit

extension Lexem {
	static func getAll(modelContext: ModelContext) -> [Lexem] {
		let fetchDescriptor = FetchDescriptor<Lexem>()
		do {
			return try modelContext.fetch(fetchDescriptor)
		} catch {
			return []
		}
	}
	
	static func getAllDescriptor() -> FetchDescriptor<Lexem> {
		return FetchDescriptor<Lexem>(sortBy: [.init(\.word)])
	}
	
	static func save(lexemes: [Lexem], modelContext: ModelContext) throws {
		modelContext.insertAll(lexemes)
		try modelContext.save()
	}
	
	static func insert(lexem: Lexem, modelContext: ModelContext, autoSave: Bool = true) throws {
		modelContext.insert(lexem)
		
		if autoSave {
			try modelContext.save()
		}
	}
	
	private static func isNounGroupAlreadySaved(nouns: [Noun], existingLexemes: [Lexem]) -> Bool {
		let word = nouns[0].german
		return existingLexemes.contains { lexem in lexem.word == word }
	}
	
	private static func filterNounsToSave(word: String, existingLexemes: [Lexem]) -> Bool {
		let isNoun = word.first?.isUppercase
		if isNoun == false {
			return false
		}
		
		let alreadySaved = existingLexemes.contains { $0.word.lowercased() == word.lowercased() }
		return alreadySaved.not()
	}
	
	private static func getLexemesToSave(words: [String], existingLexemes: [Lexem]) async -> [Lexem] {
		return await words
			.filter { word in
				filterNounsToSave(word: word, existingLexemes: existingLexemes)
			}
			.asyncMap { word in
				await LexemDictionary.shared.getForWord(word)
			}.flatMap { $0 }
	}
	
	static func save(words: [String], modelContext: ModelContext) async {
		do {
			let existingLexemes = Lexem.getAll(modelContext: modelContext)
			
			let lexemesToSave = await getLexemesToSave(words: words, existingLexemes: existingLexemes)
			try Lexem.save(lexemes: lexemesToSave, modelContext: modelContext)
		} catch {
			print(error)
		}
	}
	
	static func delete(lexem: Lexem, modelContext: ModelContext) throws {
		modelContext.delete(lexem)
		try modelContext.save()
	}
}
