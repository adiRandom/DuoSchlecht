//
//  CloudKitManager.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 22.04.2025.
//
import CloudKit

class CloudKitManager {
	static func saveToCloudKit(_ value: any CKObject) async throws -> CKRecord.ID {
		return try await CKContainer.default().privateCloudDatabase.save(value.toCKRecord()).recordID
	}

	static func deleteFromCloudKit(_ value: any CKObject) async throws {
		try await CKContainer.default().privateCloudDatabase.deleteRecord(withID: value.ckId)
	}

	static func fetchAllFromCloudKit<T: CKObject>(recordType: String, type: T.Type) async throws -> [T.RecordType] {
		let query = CKQuery(recordType: recordType, predicate: NSPredicate())
		let result = try await CKContainer.default().privateCloudDatabase.records(matching: query, inZoneWith: nil)
		return result.map { result in T.fromCKRecord(result) }
	}

	static func backupForExistingUsers(types: [any CKObject.Type]) async throws {
		for type in types {
			if await type.fetchAllFromCloudKit().count == 0{
				try? await type.saveAllToCloudKit()
			}
		}
	}
}
