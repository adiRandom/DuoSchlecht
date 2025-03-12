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

typealias WordMap = [String: [Noun]]

private func loadNounsFromFile() -> [String: [Noun]] {
	guard let jsonData = NSDataAsset(name: NOUNS_FILE_NAME)?.data else {
		print("Failed to load JSON from assets")
		return [:]
	}
	
	do {
		let nouns = try JSONDecoder().decode([Noun].self, from: jsonData)
		return nouns.reduce(into: [:]) { result, noun in
			if result[noun.german] == nil {
				result[noun.german.lowercased()] = [noun]
			} else {
				result[noun.german.lowercased()]?.append(noun)
			}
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
	
	private static func isNounGroupAlreadySaved(nouns: [Noun], existingLexemes: [Lexem]) -> Bool {
		let word = nouns[0].german
		return existingLexemes.contains { lexem in lexem.word == word }
	}
	
	private static func mapNounGroupToLexemDto(_ nounGroup: [Noun]) -> [Lexem] {
		return nounGroup.map { noun in Lexem(word: noun.german, translation: noun.english, gender: noun.gender) }
	}
	
	private static func getLexemesToSave(words: [String], existingLexemes: [Lexem], nouns: WordMap) -> [Lexem] {
		let nounsForWords = words
			.filter { word in word.first?.isUppercase == true}
			.compactMap { word in nouns[word.lowercased()] }
		
		return nounsForWords.filter { nounGroup in
			isNounGroupAlreadySaved(nouns: nounGroup, existingLexemes: existingLexemes)
		}.flatMap(mapNounGroupToLexemDto)
	}
	
	static func save(words: [String], modelContext: ModelContext) async {
		do {
			let nouns = loadNounsFromFile()
			let existingLexemes = Lexem.getAll(modelContext: modelContext)
			
			let lexemesToSave = getLexemesToSave(words: words, existingLexemes: existingLexemes, nouns: nouns)
			try Lexem.save(lexemes: lexemesToSave, modelContext: modelContext)
		} catch {
			print(error)
		}
	}
}
