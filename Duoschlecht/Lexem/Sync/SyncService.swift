//
//  SyncService.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.03.2025.
//

import DuolingoApi
import UIKit

private struct DuolingoMessage: Codable {
	let authToken: String
	let userId: String
}

struct SyncService {
	private func deserializeMessage(webViewResult: [String: String]) -> DuolingoMessage? {
		if webViewResult.index(forKey: "authToken") == nil || webViewResult.index(forKey: "userId") == nil {
			return nil
		}

		return DuolingoMessage(authToken: webViewResult["authToken"]!, userId: webViewResult["userId"]!)
	}

	func getLexemes(webViewResult: [String: String]) async throws {
//		guard let decodedMessage = deserializeMessage(webViewResult: webViewResult) else {
//			return
//		}
//
//		let apiClient = try DuolingoApiClient(userId: decodedMessage.userId, authToken: decodedMessage.authToken)
//		let lexemes = try await apiClient.getKnownWords()
////		await Lexem.save(dtos: lexemes, modelContext: DatabaseManager.getModelContext())
//
//		UserDefaultsWrapper.lastSyncTime = Date()
	}

	func getLexemes(videoData: Data) async throws{
		// Create a temporary file to store the video
		let tempDirectory = FileManager.default.temporaryDirectory
		let tempFileURL = tempDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("mp4")

		try videoData.write(to: tempFileURL)

		// Process the video with VideoAnalyzer
		let analyzer = VideoAnalyzer()
		let words = try await analyzer.analyzeVideo(at: tempFileURL)
		await Lexem.save(words: Array(words), modelContext: DatabaseManager.getModelContext())

		// Clean up temporary file
		try? FileManager.default.removeItem(at: tempFileURL)
		UserDefaultsWrapper.lastSyncTime = Date()
	}
}
