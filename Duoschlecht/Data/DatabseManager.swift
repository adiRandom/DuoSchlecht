import Foundation
import SwiftData

let DB_FILE = "database.sqlite"

public class DatabaseManager {
	public static var shared = DatabaseManager()

	@Lateinit
	public var container: ModelContainer

	public func configure(models: any PersistentModel.Type..., valueTransformers: BaseValueTransformer...) {
		valueTransformers.forEach{ transformer in
			transformer.register()
		}

		do {
			// Get the shared App Group container URL
			guard let appGroupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: SHARED_GROUP_ID)
			else {
				fatalError("Unable to find shared app group container")
			}

			let schema = Schema(models)

			// Create the SwiftData model container
			let configuration = ModelConfiguration(
				url: appGroupURL.appendingPathComponent(DB_FILE)
			)

			// Register your models here
			self.container = try ModelContainer(for: schema, configurations: configuration)
			
			afterConfigure()
		} catch {
			fatalError("Failed to create SwiftData container: \(error)")
		}
	}
	
	private func afterConfigure(){
		let context = DatabaseManager.getModelContext()
		LexemService.shared.loadIntoDb(modelContext: context)
	}

	public static func getModelContext() -> ModelContext {
		let context = ModelContext(DatabaseManager.shared.container)
		context.autosaveEnabled = true

		return context
	}
}
