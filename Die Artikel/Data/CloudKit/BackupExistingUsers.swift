//
//  BackupExistingUsersService.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 30.04.2025.
//
import SwiftData

extension CKEntity {
	static func backupForExistingUsers(modelContext: ModelContext) async throws {
		if await fetchAllFromCloudKit().count == 0 {
			let entities = await getAllEntities(modelContext: modelContext)
			try? await entities.saveToCloudKit()
		}
	}
}
