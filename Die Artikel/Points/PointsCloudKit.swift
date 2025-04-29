//
//  PointsCloudKit.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 29.04.2025.
//

import CloudKit

private let POINTS_RECORD_TYPE = "Points"

extension Points: CKObject {
	static func fromCKRecord(_ record: CKRecord) -> Points {
		return Points(points: record["points"] as! Int, rawGameMode: record["rawGameMode"] as! String)
	}
	
	static func fetchAllFromCloudKit() async -> [Points] {
		return (try? await CloudKitManager.fetchAllFromCloudKit(recordType: POINTS_RECORD_TYPE, type: Points.self)) ?? ([] as [Points])
	}
	
	typealias RecordType = Points
	
	var ckId: CKRecord.ID {
		CKRecord.ID(recordName: self.rawGameMode)
	}
	
	func getRecordType() -> String {
		return POINTS_RECORD_TYPE
	}
	
	func toCKRecord() -> CKRecord {
		var record = CKRecord(recordType: POINTS_RECORD_TYPE)
		record["points"] = self.points
		record["rawGameMode"] = self.rawGameMode
		
		return record
	}
	
	func saveToCloudKit() async throws {
		try await CloudKitManager.saveToCloudKit(self)
	}
	
	func deleteFromCloudKit() async throws {
		try await CloudKitManager.deleteFromCloudKit(self)
	}
	
	static func saveAllToCloudKit() async throws {
		let modelContext = DatabaseManager.getModelContext()
		let highScores = Points.getAllHighScores(modelContext: modelContext)
		
		await highScores.asyncForEach{ points in
			try? await CloudKitManager.saveToCloudKit(points)
		}
	}
}
