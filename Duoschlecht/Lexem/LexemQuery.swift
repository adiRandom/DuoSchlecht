//
//  Query.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.03.2025.
//

import DuolingoApi
import SwiftData
import UIKit

private let NOUNS_FILE_NAME = "nouns"

private func loadNounsFromFile() -> [Noun] {
	guard let jsonData = NSDataAsset(name: NOUNS_FILE_NAME)?.data else {
		print("Failed to load JSON from assets")
		return []
	}
	
	do {
		return try JSONDecoder().decode([Noun].self, from: jsonData)
	} catch {
		print("Error parsing JSON: \(error)")
		return []
	}
}

extension Lexem {
	static func getAll(modelContext: ModelContext) -> [Lexem] {
		let fetchDescriptor = FetchDescriptor<Lexem>()
		do {
			return try modelContext.fetch(fetchDescriptor)
		} catch {
			return []
		}
	}
	
	static func save(lexemes: [Lexem], modelContext: ModelContext) throws {
		modelContext.insertAll(lexemes)
		try modelContext.save()
	}
	
	private static func getGender(nouns: [Noun], german: String, english: String) async -> Gender? {
		let posibleNouns = nouns.filter { noun in noun.german.lowercased() == german.lowercased() }
		print(posibleNouns)
		
		return nouns.first { noun in
			noun.german.lowercased() == german.lowercased() &&
				noun.english.lowercased() == english.lowercased()
		}?.gender
	}
	
	private static func filterLexemsToSave(dtos: [LexemDto], nouns: [Noun]) -> [LexemDto]{
		return dtos.filter{ lexem in
			let startsWithCapital = lexem.text.first?.isUppercase ?? false
			let isInAllNouns = nouns.contains(where: { noun in noun.german.lowercased() == lexem.text.lowercased() })
			
			return startsWithCapital && isInAllNouns
		}
	}
	
	static func save(dtos: [LexemDto], modelContext: ModelContext) async {
		do {
			let nouns = loadNounsFromFile()
			let existingLexemes = Lexem.getAll(modelContext: modelContext)
			
			let lexemesToSave = filterLexemsToSave(dtos: dtos, nouns: nouns)
			let lexemes = await lexemesToSave.asyncMap { lexem in
				let gender = await Lexem.getGender(
					nouns: nouns,
					german: lexem.text,
					english: lexem.translations.first!
				)
				return Lexem(word: lexem.text, translations: lexem.translations, gender: gender)
			}.filter { lexem in lexem.gender != nil }
			
			try Lexem.save(lexemes: lexemes, modelContext: modelContext)
		} catch {
			print(error)
		}
	}
}
