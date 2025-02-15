import Foundation
import SwiftData

let SHARED_GROUP_ID = "group.3NTA26LD35.app.randomsoft.Duoschlecht"
let DB_FILE = "database.sqlite"

public struct DatabaseManager {
	public static var shared = DatabaseManager()

	static public func getModelContext() -> ModelContext {
		let context =  ModelContext(DatabaseManager.shared.container)
		context.autosaveEnabled = true
		
		return context
	}

	// The shared container for SwiftData
	public lazy var container: ModelContainer = {
		TranslationValueTransformer.register()
		GenderValueTransformer.register()
		
		do {
			// Get the shared App Group container URL
			guard let appGroupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: SHARED_GROUP_ID)
			else {
				fatalError("Unable to find shared app group container")
			}

			// Create the SwiftData model container
			let configuration = ModelConfiguration(
				url: appGroupURL.appendingPathComponent(DB_FILE)
			)
			

			// Register your models here
			return try ModelContainer(for: Lexem.self, configurations: configuration)
		} catch {
			fatalError("Failed to create SwiftData container: \(error)")
		}
	}()
}
