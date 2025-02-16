//
//  LexemRepository.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 30.01.2025.
//

import SwiftData

public class LexemService {
	public static let shared = LexemService()
	
	private func getAllLexemes() throws -> [Lexem] {
		do {
			let file = ShareFileWrapper(fileName: LEXEM_FILE)
			let lexemes = try file?.read(type: [Lexem].self) ?? []
			return lexemes
		} catch {
			return []
		}
	}
	
	private func getGender(for word: String) async -> Gender? {
		return .Male
		// TODO: Implement api
	}
	
	public func saveLexemes(lexemes dtos: [LexemDto]) async {
		do {
			let existingLexemes = try getAllLexemes()
			let lexemesToSave = dtos.filter { lexem in !existingLexemes.contains { knownLexem in knownLexem.word == lexem.text } }
			let lexemes = await lexemesToSave.asyncMap { lexem in
				let gender = await self.getGender(for: lexem.text)
				return Lexem(word: lexem.text, translations: lexem.translations, gender: gender)
			}
			
			saveToFile(lexemes: lexemes)
		} catch {
			print(error)
		}
	}
	
	private func saveToFile(lexemes: [Lexem]) {
		let file = ShareFileWrapper(fileName: LEXEM_FILE)
		if let exists = file?.exists(), !exists {
			file?.create()
		}
		file?.write(data: lexemes)
	}
	
	public func loadIntoDb(modelContext: ModelContext) {
		do {
			let file = ShareFileWrapper(fileName: LEXEM_FILE)
			let lexemes = try file?.read(type: [Lexem].self) ?? []
			
			try modelContext.delete(model: Lexem.self)
			modelContext.insertAll(lexemes)
			try modelContext.save()
		} catch {
			print(error)
		}
	}

	private init() {}
}
