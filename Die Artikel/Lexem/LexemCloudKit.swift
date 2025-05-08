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
		let author = record["author"] as! String?
		let authorUrl = record["authorUrl"] as! String?
		let imageUrl = record["imageUrl"] as! String?
		let unsplashUrl = record["unsplashUrl"] as! String?
		
		var image: UnsplashImage? = nil
		if author != nil && authorUrl != nil && imageUrl != nil && unsplashUrl != nil {
			image = UnsplashImage(
				author: author!,
				authorUrl: authorUrl!,
				url: imageUrl!,
				unsplashUrl: unsplashUrl!,
			)
		}
		
		return Lexem(
			id: UUID(uuidString: record.recordID.recordName)!,
			word: record["word"] as! String,
			translations: record["translations"] as! [String],
			gender: Gender(rawValue: record["gender"] as! String)!,
			image: image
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
		record["imageUrl"] = image?.url
		record["author"] = image?.author
		record["authorUrl"] = image?.authorUrl
		record["unsplashUrl"] = image?.unsplashUrl
		return record
	}
}
