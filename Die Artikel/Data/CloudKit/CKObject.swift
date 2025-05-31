//
//  CKRecordable.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 22.04.2025.
//
import CloudKit

protocol CKObject {
	var ckId: CKRecord.ID { get }
	func toCKRecord() -> CKRecord
	func saveToCloudKit() async throws 
	func deleteFromCloudKit() async throws

	static func getRecordType() -> String
	static func fromCKRecord(_ record: CKRecord) -> Self
	static func fetchAllFromCloudKit() async -> [Self]
}

extension CKObject{
	func saveToCloudKit() async throws{
		try await CloudKitManager.saveToCloudKit(self)
	}
	func deleteFromCloudKit() async throws{
		try await CloudKitManager.deleteFromCloudKit(self)
	}
    
    func updateCloudKit() async throws{
        try await CloudKitManager.updateCloudKit(self)
    }

	static func fetchAllFromCloudKit() async -> [Self]{
		return (try? await CloudKitManager.fetchAllFromCloudKit(recordType: getRecordType(), type: self)) ?? ([] as [Self])
	}
}

extension Array where Element: CKObject{
	func saveToCloudKit() async throws{
		await self.asyncForEach{ object in
			try? await CloudKitManager.saveToCloudKit(object)
		}
	}
}
