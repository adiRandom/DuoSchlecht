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

typealias SlugMap = [String: Gender]

// Return map slug->gender
private func loadNounsFromFile() -> SlugMap {
	guard let jsonData = NSDataAsset(name: NOUNS_FILE_NAME)?.data else {
		print("Failed to load JSON from assets")
		return [:]
	}
	
	do {
		let nouns = try JSONDecoder().decode([Noun].self, from: jsonData)
		return nouns.reduce(into: [:]) { result, noun in
			result[Lexem.getSlug(word: noun.german, translation: noun.english)] = noun.gender
		}
	} catch {
		print("Error parsing JSON: \(error)")
		return [:]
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
	
	private static func filterLexemsToSave(dtos: [LexemDto], existingLexemes: [Lexem], slugs: SlugMap) -> [LexemDto] {
		let flatTranslationDtos = dtos.flatMap { dto in
			dto.translations.map { translation in
				LexemDto(text: dto.text, translations: [translation])
			}
		}
		
		return flatTranslationDtos.filter { lexem in
			let slug = Lexem.getSlug(word: lexem.text, translation: lexem.translations.first!)
			let startsWithCapital = lexem.text.first?.isUppercase ?? false
			let isAlreadySaved = existingLexemes.contains { existingLexem in existingLexem.slug == slug }
			let isInAllNouns = slugs[slug] != nil
			
			return startsWithCapital && isInAllNouns && isAlreadySaved.not()
		}
	}
	
	static func save(dtos: [LexemDto], modelContext: ModelContext) async {
		do {
			let nouns = loadNounsFromFile()
			let existingLexemes = Lexem.getAll(modelContext: modelContext)
			
			let lexemesToSave = filterLexemsToSave(dtos: dtos, existingLexemes: existingLexemes, slugs: nouns)
			let lexemes = await lexemesToSave.asyncMap { lexem in
				let gender = nouns[Lexem.getSlug(word: lexem.text, translation: lexem.translations.first!)]
				return Lexem(word: lexem.text, translations: lexem.translations.first!, gender: gender)
			}.filter { lexem in lexem.gender != nil }
			
			try Lexem.save(lexemes: lexemes, modelContext: modelContext)
		} catch {
			print(error)
		}
	}
}
