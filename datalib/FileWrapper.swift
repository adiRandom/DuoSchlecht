//
//  FileWrapper.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 16.02.2025.
//

class ShareFileWrapper {
	private var fileHandle: FileHandle?
	private let fileURL: URL

	init?(fileName: String) {
		let fileManager = FileManager.default
		guard let appGroupURL = fileManager.containerURL(forSecurityApplicationGroupIdentifier: SHARED_GROUP_ID) else {
			return nil
		}

		fileURL = appGroupURL.appendingPathComponent(fileName)
	}

	func write(data: Codable) {
		guard let fileHandle = fileHandle else {
			print("File handle is not available")
			return
		}
		do {
			let json = try JSONEncoder().encode(data)
			fileHandle.write(json)
		} catch {
			print("Error serializing object: \(error)")
		}
	}

	func read<T: Codable>(type: T.Type) throws -> T {
		let data = try Data(contentsOf: fileURL)
		let decoder = JSONDecoder()
		return try decoder.decode(T.self, from: data)
	}

	func clear() throws {
		try FileManager.default.removeItem(at: fileURL)
	}

	func exists() -> Bool {
		return FileManager.default.fileExists(atPath: fileURL.path)
	}

	func create() {
		let fileManager = FileManager.default

		// Create the file if it doesn't exist
		if !fileManager.fileExists(atPath: fileURL.path) {
			fileManager.createFile(atPath: fileURL.path, contents: nil, attributes: nil)
		}

		do {
			// Open the file for writing
			fileHandle = try FileHandle(forWritingTo: fileURL)
		} catch {
			print("Error opening file: \(error)")
		}
	}

	deinit {
		// Close the file when the instance is deallocated
		fileHandle?.closeFile()
	}
}
