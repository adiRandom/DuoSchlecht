//
//  LexemCloudKit.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 29.04.2025.
//
import CloudKit

private let LEXEM_RECORD_TYPE = "lexem"

extension Lexem: CKObject {
	static func saveAllToCloudKit() async throws {
		let modelContext = DatabaseManager.getModelContext()
		let allLexemes = await Lexem.getAll(modelContext: modelContext)
		
		await allLexemes.asyncForEach{ lexem in
			try? await CloudKitManager.saveToCloudKit(lexem)
		}
	}
	
	func saveToCloudKit() async throws {
		try await CloudKitManager.saveToCloudKit(self)
	}
	
	func deleteFromCloudKit() async throws {
		try await CloudKitManager.deleteFromCloudKit(self)
	}
	
	static func fetchAllFromCloudKit() async -> [Lexem] {
		return (try? await CloudKitManager.fetchAllFromCloudKit(recordType: LEXEM_RECORD_TYPE, type: Lexem.self)) ?? ([] as [Lexem])
	}
	
	var ckId: CKRecord.ID {
		CKRecord.ID(recordName: id.uuidString)
	}
	
	static func fromCKRecord(_ record: CKRecord) -> Lexem {
		return Lexem(
			id: UUID(uuidString: record.recordID.recordName)!,
			word: record["word"] as! String,
			translations: record["translatons"] as! [String],
			gender: Gender(rawValue: record["gender"] as! String)!,
			imageUrl: record["imageUrl"] as? String
		)
	}
	
	typealias RecordType = Lexem
	
	func getRecordType() -> String {
		return LEXEM_RECORD_TYPE
	}
	
	internal func toCKRecord() -> CKRecord {
		var record = CKRecord(recordType: LEXEM_RECORD_TYPE)
		record["word"] = word
		record["translatons"] = translations
		record["gender"] = gender?.rawValue
		record["imageUrl"] = imageUrl
		return record
	}
}
