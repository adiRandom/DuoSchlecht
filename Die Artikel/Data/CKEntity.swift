//
//  CKEntity.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 30.04.2025.
//
import SwiftData

protocol CKEntity: CKObject, Entity {
	func delete(modelContext: ModelContext) throws
	func insert(modelContext: ModelContext, autoSave: Bool) throws
	
	static func getAll(modelContext: ModelContext) async -> [Self]
	static func getAllDescriptor() -> FetchDescriptor<Self>
}

extension CKEntity {
	func delete(modelContext: ModelContext) throws {
		try self.deleteEntity(modelContext: modelContext)
		
		Task {
			try? await self.deleteFromCloudKit()
		}
	}
    
    
    func update(modelContext: ModelContext) async throws {
        print("Hello world")
        try? self.modelContext?.save()
        Task {
            try? await self.updateCloudKit()
        }
    }

	func insert(modelContext: ModelContext, autoSave: Bool = true) throws {
		try self.insertEntity(modelContext: modelContext, autoSave: autoSave)
		
		Task {
			try? await self.saveToCloudKit()
		}
	}
	
	static func getAllDescriptor() -> FetchDescriptor<Self> {
		Task{
			let modelContext = DatabaseManager.getModelContext()
			let entities = self.getAllEntities(modelContext: modelContext)
			if entities.isEmpty {
				let remoteEntities = await self.fetchAllFromCloudKit()
				try? remoteEntities.saveEntities(modelContext: modelContext)
			}
		}
		
		return self.getAllEntitiesDescriptor()
	}
	
	static func getAll(modelContext: ModelContext) async -> [Self] {
		let entities = self.getAllEntities(modelContext: modelContext)
		if entities.isEmpty {
			let remoteEntities = await self.fetchAllFromCloudKit()
			try? remoteEntities.saveEntities(modelContext: modelContext)
		}
		
		return entities
	}
}

extension Array where Element: CKEntity {
	func save(modelContext: ModelContext) throws {
		try self.saveEntities(modelContext: modelContext)
		
		Task {
			try? await self.saveToCloudKit()
		}
	}
}
