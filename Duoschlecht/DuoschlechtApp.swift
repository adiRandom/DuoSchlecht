//
//  DuoschlechtApp.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 19.01.2025.
//

import datalib
import SwiftData
import SwiftUI

@main
struct DuoschlechtApp: App {
	init() {
		DatabaseManager.shared.configure(models: Lexem.self, Points.self,
										 valueTransformers: GenderValueTransformer(), TranslationValueTransformer())
	}

	var body: some Scene {
		WindowGroup {
			ContentView()
		}
		.modelContainer(DatabaseManager.shared.container)
	}
}
