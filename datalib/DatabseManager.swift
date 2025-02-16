import Foundation
import SwiftData

let SHARED_GROUP_ID = "group.3NTA26LD35.app.randomsoft.Duoschlecht"
let DB_FILE = "database.sqlite"

private let BASE_MODELS: [any PersistentModel.Type] = [Lexem.self]
private let BASE_VALUE_TRANSFORMERS: [BaseValueTransformer] = [GenderValueTransformer(), TranslationValueTransformer()]

public class DatabaseManager {
	public static var shared = DatabaseManager()

	@Lateinit
	public var container: ModelContainer
	
	init(){
		configure()
	}

	public func configure(models: any PersistentModel.Type..., valueTransformers: BaseValueTransformer...) {
		var allModels = Array(BASE_MODELS)
		allModels.append(contentsOf: models)
		
		var allValueTransformers = Array(BASE_VALUE_TRANSFORMERS)
		allValueTransformers.append(contentsOf: valueTransformers)
		
		allValueTransformers.forEach{ transformer in
			transformer.register()
		}

		do {
			// Get the shared App Group container URL
			guard let appGroupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: SHARED_GROUP_ID)
			else {
				fatalError("Unable to find shared app group container")
			}

			let schema = Schema(allModels)

			// Create the SwiftData model container
			let configuration = ModelConfiguration(
				url: appGroupURL.appendingPathComponent(DB_FILE)
			)

			// Register your models here
			self.container = try ModelContainer(for: schema, configurations: configuration)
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
