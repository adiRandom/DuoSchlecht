import Foundation
import SwiftData

let DB_FILE = "database.sqlite"

public class DatabaseManager {
	public static var shared = DatabaseManager()

	@Lateinit
	public var container: ModelContainer

	public func configure(models: any PersistentModel.Type..., valueTransformers: BaseValueTransformer...) {
		valueTransformers.forEach { transformer in
			transformer.register()
		}

		do {
			let schema = Schema(models)

			// Create the SwiftData model container
			let configuration = ModelConfiguration(cloudKitDatabase: ModelConfiguration.CloudKitDatabase.none)

			// Register your models here
			self.container = try ModelContainer(for: schema, migrationPlan: MigrationPlan.self, configurations: configuration)
		} catch {
			fatalError("Failed to create SwiftData container: \(error)")
		}
	}

	public static func getModelContext() -> ModelContext {
		let context = ModelContext(DatabaseManager.shared.container)
		context.autosaveEnabled = true

		return context
	}
}
