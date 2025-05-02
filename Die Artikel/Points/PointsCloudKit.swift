//
//  PointsCloudKit.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 29.04.2025.
//

import CloudKit

private let POINTS_RECORD_TYPE = "Points"

extension Points: CKObject {
	static func getRecordType() -> String {
		return POINTS_RECORD_TYPE
	}
	
	static func fromCKRecord(_ record: CKRecord) -> Points {
		return Points(points: record["points"] as! Int, rawGameMode: record["rawGameMode"] as! String)
	}
	
	var ckId: CKRecord.ID {
		CKRecord.ID(recordName: self.rawGameMode)
	}
	
	func toCKRecord() -> CKRecord {
		var record = CKRecord(recordType: POINTS_RECORD_TYPE, recordID: ckId)
		record["points"] = self.points
		record["rawGameMode"] = self.rawGameMode
		
		return record
	}
}
