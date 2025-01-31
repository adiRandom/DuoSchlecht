//
//  SafariWebExtensionHandler.swift
//  Duoschlecht-Sync
//
//  Created by Adrian Pascu on 19.01.2025.
//

import os.log
import datalib
import SafariServices

class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
	private func deserializeMessage(message: String) throws -> DuolingoMessage? {
		if let jsonData = message
			.replacingOccurrences(of: "Optional(", with: "")
			.replacingOccurrences(of: ")", with: "")
			.data(using: .utf8)
		{
			return try JSONDecoder().decode(DuolingoMessage?.self, from: jsonData)
		} else {
			return nil
		}
	}

	private func getLexemes(message: String, onComplete: @escaping () -> Void) throws {
		guard let decodedMessage = try deserializeMessage(message: message) else {
			return
		}

		let apiClient = try DuolingoApiClient(userId: decodedMessage.userId, authToken: decodedMessage.authToken)
		Task {
			let lexemes = try await apiClient.getKnownWords()
			let dtos = lexemes.map{return LexemDto(text: $0.text, translations: $0.translations)}
			await LexemRepository.shared.saveLexemes(lexemes: dtos)
			onComplete()
		}
	}

	func beginRequest(with context: NSExtensionContext) {
		let request = context.inputItems.first as? NSExtensionItem

		let message: Any?
		if #available(iOS 15.0, macOS 11.0, *) {
			message = request?.userInfo?[SFExtensionMessageKey]
		} else {
			message = request?.userInfo?["message"]
		}

		do {
			try getLexemes(message: String(describing: message)) {
				let response = NSExtensionItem()
				context.completeRequest(returningItems: [response], completionHandler: nil)
			}
		} catch {
			os_log("Error: %@", log: .init(subsystem: "com.adrianpascu.DuoschlechtSync", category: "SafariWebExtensionHandler"), String(describing: error))
			context.cancelRequest(withError: error)
		}
	}
}
