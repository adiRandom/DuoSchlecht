//
//  PreviewDatabase.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 16.02.2025.
//


import SwiftData

public let testLexemes = [
	Lexem(word: "Test", translation: "translation1", gender: .Male),
	Lexem(word: "Test2", translation: "translation1", gender: .Female),
	Lexem(word: "TestLonger", translation: "translation1", gender: .Neuter)
]


public var previewDatabsaeContainer: ModelContainer {
	do{
		TranslationValueTransformer().register()
		GenderValueTransformer().register()
		let config = ModelConfiguration(isStoredInMemoryOnly: true)
		let modelContainer = try ModelContainer(for: Lexem.self, Points.self, configurations: config)
		
		Task{ @MainActor in
			let modelContext = modelContainer.mainContext
			testLexemes.forEach{
				modelContext.insert($0)
			}
			try modelContext.save()
		}
		
		return modelContainer
	} catch{
		fatalError("Failed init preview db")
	}
	
}
