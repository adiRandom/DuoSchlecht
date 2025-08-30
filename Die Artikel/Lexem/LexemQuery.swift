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

extension Lexem: Entity {
    func deleteEntity(modelContext: ModelContext) throws {
        print("Deleting \(self.word)")
        modelContext.delete(self)
        try modelContext.save()
    }
    
    static func getAllEntitiesDescriptor() -> FetchDescriptor<Lexem> {
        return FetchDescriptor<Lexem>(sortBy: [.init(\.word)])
    }
	
    static func save(words: [String], modelContext: ModelContext) async {
        do {
            let existingLexemes = Lexem.getAllEntities(modelContext: modelContext)
			
            let lexemesToSave = await getLexemesToSave(words: words, existingLexemes: existingLexemes)
            try lexemesToSave.save(modelContext: modelContext)
			
            Lexem.loadImageUrls(lexemes: lexemesToSave)
        } catch {
            print(error)
        }
    }
	
    private static func loadImageUrls(lexemes: [Lexem]) {
        Task {
            let modelContext = DatabaseManager.getModelContext()
            await withTaskGroup(of: Void.self) { group in
                for lexem in lexemes {
                    group.addTask {
                        await lexem.getImage()
                    }
                }
            }
			
            try? modelContext.save()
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
        return await
            Array(Set(words))
            .filter { word in
                self.filterNounsToSave(word: word, existingLexemes: existingLexemes)
            }
            .asyncMap { word in
                await LexemDictionary.shared.getForWord(word)
            }.flatMap { $0 }
    }
}
