//
//  CloudKitManager.swif
//  Die Artikel
//
//  Created by Adrian Pascu on 22.04.2025.
//
import CloudKit

class CloudKitManager {
    static func saveToCloudKit(_ value: any CKObject) async throws -> CKRecord.ID {
        do {
            let id = try await CKContainer.default().privateCloudDatabase.save(value.toCKRecord()).recordID
            print(id)
            return id
        } catch {
            print("CK Error for id \(value.ckId): \(error)")
            throw error
        }
    }

    static func updateCloudKit(_ value: any CKObject) async throws {
        do {
            try await CKContainer.default()
                .privateCloudDatabase
                .modifyRecords(
                    saving: [value.toCKRecord()],
                    deleting: [],
                    savePolicy: .changedKeys
                )
        } catch {
            print("CK Error for id \(value.ckId): \(error)")
            throw error
        }
    }

    static func deleteFromCloudKit(_ value: any CKObject) async throws {
        try await CKContainer.default().privateCloudDatabase.deleteRecord(withID: value.ckId)
    }

    static func fetchAllFromCloudKit<T: CKObject>(recordType: String, type: T.Type) async throws -> [T] {
        let query = CKQuery(recordType: recordType, predicate: NSPredicate(value: true))
        let result = try await CKContainer.default().privateCloudDatabase.records(
            matching: query,
            inZoneWith: nil,
            desiredKeys: nil,
            resultsLimit: CKQueryOperation.maximumResults
        ).matchResults
        return result.compactMap { _, result in try? result.get() }
            .map { result in T.fromCKRecord(result) }
    }
}
