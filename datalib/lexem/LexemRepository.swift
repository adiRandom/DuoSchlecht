//
//  LexemRepository.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 30.01.2025.
//

import SwiftData

public class LexemRepository {
	public static let shared = LexemRepository()
	
	private func getAllLexemes() throws -> [Lexem] {
		let modelContext = DatabaseManager.getModelContext()
		return try modelContext.fetch(FetchDescriptor<Lexem>())
	}
	
	private func getGender(for word: String) async -> Gender? {
		return .Male
		// TODO: Implement api
	}
	
	public func saveLexemes(lexemes dtos: [LexemDto]) async {
		do {
			let modelContext = DatabaseManager.getModelContext()
			let existingLexemes = try getAllLexemes()
			let lexemesToSave = dtos.filter { lexem in !existingLexemes.contains { knownLexem in knownLexem.word == lexem.text } }
			let lexemes = await lexemesToSave.asyncMap { lexem in
				let gender = await self.getGender(for: lexem.text)
				return Lexem(word: lexem.text, translations: lexem.translations, gender: gender)
			}
			
			for lexem in lexemes {
				modelContext.insert(lexem)
			}
			try modelContext.save()
		} catch {
			print(error)
		}
	}

	private init() {}
}
