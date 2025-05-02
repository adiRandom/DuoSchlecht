//
//  LexemCloudKit.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 29.04.2025.
//
import CloudKit

private let LEXEM_RECORD_TYPE = "lexem"

extension Lexem: CKObject {
	static func fromCKRecord(_ record: CKRecord) -> Lexem {
		return Lexem(
				id: UUID(uuidString: record.recordID.recordName)!,
				word: record["word"] as! String,
				translations: record["translations"] as! [String],
				gender: Gender(rawValue: record["gender"] as! String)!,
				imageUrl: record["imageUrl"] as? String
			)
		}
	
	var ckId: CKRecord.ID {
		CKRecord.ID(recordName: id.uuidString)
	}
	
	
	static func getRecordType() -> String {
		return LEXEM_RECORD_TYPE
	}
	
	internal func toCKRecord() -> CKRecord {
		var record = CKRecord(recordType: LEXEM_RECORD_TYPE, recordID: ckId)
		record["word"] = word
		record["translations"] = translations
		record["gender"] = gender?.rawValue
		record["imageUrl"] = imageUrl
		return record
	}
}
