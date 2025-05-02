//
//  Entity.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 30.04.2025.
//

import SwiftData

protocol Entity: PersistentModel {
	func deleteEntity(modelContext: ModelContext) throws
	func insertEntity(modelContext: ModelContext, autoSave: Bool) throws
	
	static func getAllEntities(modelContext: ModelContext) async -> [Self]
	static func getAllEntitiesDescriptor() -> FetchDescriptor<Self>
}

extension Array where Element: Entity {
	func saveEntities(modelContext: ModelContext) throws{
		modelContext.insertAll(self)
		try modelContext.save()
	}
}

extension Entity{
	func deleteEntity(modelContext: ModelContext) throws{
		modelContext.delete(self)
		try modelContext.save()
	}
	func insertEntity(modelContext: ModelContext, autoSave: Bool = true) throws{
		modelContext.insert(self)
		if autoSave {
			try modelContext.save()
		}
	}
	
	static func getAllEntities(modelContext: ModelContext) async -> [Self]{
		do {
			return try modelContext.fetch(getAllEntitiesDescriptor())
		} catch {
			return []
		}
	}
	
	static func getAllEntitiesDescriptor() -> FetchDescriptor<Self> {
		return FetchDescriptor<Self>()
	}
}
