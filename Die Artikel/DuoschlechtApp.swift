//
//  DuoschlechtApp.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 19.01.2025.
//

import SwiftData
import SwiftUI
import Firebase

class AppDelegate: NSObject, UIApplicationDelegate {
	func application(_ application: UIApplication,
	                 didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool
	{
		FirebaseApp.configure()
		return true
	}
}

@main
struct DuoschlechtApp: App {
	@UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

	init() {
		DatabaseManager.shared.configure(models: Lexem.self, Points.self,
		                                 valueTransformers: GenderValueTransformer(), TranslationValueTransformer())
		Task {
			await LexemDictionary.shared.load()
		}
		
		preloadPoints()
		saveRemoteForExistingUsers()
	}
	
	private func saveRemoteForExistingUsers(){
		Task {
			let modelContext = DatabaseManager.getModelContext()
			try? await Lexem.backupForExistingUsers(modelContext: modelContext)
			try? await Points.backupForExistingUsers(modelContext: modelContext)
		}
	}
	
	private func preloadPoints(){
		Task{
			let modelContext = DatabaseManager.getModelContext()
			await Points.getAll(modelContext: modelContext)
		}
	}

	var body: some Scene {
		WindowGroup {
			ContentView()
		}
		.modelContainer(DatabaseManager.shared.container)
	}
}
