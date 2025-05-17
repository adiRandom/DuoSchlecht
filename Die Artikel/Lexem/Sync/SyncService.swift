//
//  SyncService.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.03.2025.
//

import Combine
import DuolingoApi
import PhotosUI
import SwiftUI
import UIKit

private struct DuolingoMessage: Codable {
	let authToken: String
	let userId: String
}

struct SyncService {
	private let videoAnalyzer = VideoAnalyzer()

	var videoProgress: CurrentValueSubject<Float, Never> {
		videoAnalyzer.currentProgress
	}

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

	private func getLexemesFromVideo(videoUrl: URL) async throws -> [Lexem]? {
		let words = try? await videoAnalyzer.analyzeVideo(at: videoUrl)
		if let words = words {
			return await words.asyncFlatMap { word in await LexemDictionary.shared.getForWord(word) }
		} else {
			return nil
		}
	}

	private func getLexemesFromImage(image: UIImage) async throws -> [Lexem]? {
		let analyzer = ImageAnalyzer()
		let words = try? await analyzer.recognizeText(in: image)

		if let words = words {
			return await words.asyncFlatMap { word in await LexemDictionary.shared.getForWord(word) }
		} else {
			return nil
		}
	}

	func getLexemes(media: PhotosPickerItem) async throws -> [Lexem]? {
		// Create a temporary file to store the video
		if let data = try? await media.loadTransferable(type: Data.self) {
			if let uiImage = UIImage(data: data) {
				return try? await getLexemesFromImage(image: uiImage)
			}
		}

		if let url = try? await media.loadTransferable(type: Movie.self) {
			return try? await getLexemesFromVideo(videoUrl: url.url)
		}

		UserDefaultsWrapper.lastSyncTime = Date()

		return nil
	}
}
