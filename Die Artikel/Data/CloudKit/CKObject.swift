//
//  CKRecordable.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 22.04.2025.
//
import CloudKit

protocol CKObject {
	associatedtype RecordType

	var ckId: CKRecord.ID { get }
	func getRecordType() -> String
	func toCKRecord() -> CKRecord
	func saveToCloudKit() async throws 
	func deleteFromCloudKit() async throws

	static func fromCKRecord(_ record: CKRecord) -> RecordType
	static func saveAllToCloudKit() async throws  
	static func fetchAllFromCloudKit() async -> [RecordType]
	
}
