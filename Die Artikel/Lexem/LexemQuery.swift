//
//  Query.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.03.2025.
//

import CloudKit
import DuolingoApi
import SwiftData
import UIKit

extension Lexem {
	static func getAll(modelContext: ModelContext) async -> [Lexem] {
		let fetchDescriptor = FetchDescriptor<Lexem>()
		do {
			let result = try modelContext.fetch(fetchDescriptor)
			if result.isEmpty, UserDefaultsWrapper.didLoadBackup.not() {
				UserDefaultsWrapper.didLoadBackup = true
				return await loadAndSaveBackup(modelContext: modelContext)
			} else {
				return result
			}
		} catch {
			return []
		}
	}
	
	private static func loadAndSaveBackup(modelContext: ModelContext) async -> [Lexem] {
		let lexemes = await Lexem.fetchAllFromCloudKit()
		try? save(lexemes: lexemes, modelContext: modelContext)
		return lexemes
	}
	
	static func getAllDescriptor() -> FetchDescriptor<Lexem> {
		return FetchDescriptor<Lexem>(sortBy: [.init(\.word)])
	}
	
	static func save(lexemes: [Lexem], modelContext: ModelContext) throws {
		modelContext.insertAll(lexemes)
		
		Task {
			try await Lexem.saveAllToCloudKit()
		}
		
		try modelContext.save()
	}
	
	static func insert(lexem: Lexem, modelContext: ModelContext, autoSave: Bool = true) throws {
		modelContext.insert(lexem)
		
		Task {
			try await lexem.saveToCloudKit()
		}
		
		if autoSave {
			try modelContext.save()
		}
	}
	
	static func save(words: [String], modelContext: ModelContext) async {
		do {
			let existingLexemes = await Lexem.getAll(modelContext: modelContext)
			
			let lexemesToSave = await getLexemesToSave(words: words, existingLexemes: existingLexemes)
			try Lexem.save(lexemes: lexemesToSave, modelContext: modelContext)
		} catch {
			print(error)
		}
	}
	
	static func delete(lexem: Lexem, modelContext: ModelContext) throws {
		modelContext.delete(lexem)
		
		Task {
			try await lexem.deleteFromCloudKit()
		}
		try modelContext.save()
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
}

