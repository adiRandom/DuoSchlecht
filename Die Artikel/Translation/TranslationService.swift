//
//  TranslationService.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 04.05.2025.
//

import MLKitTranslate

class TranslationService{
	private static let options = TranslatorOptions(sourceLanguage: .german, targetLanguage: .english)
	private static let englishGermanTranslator = Translator.translator(options: options)
	
	static func preloadModel() async{
		let allowCellularAccess = CellularPermissionRequest	.isOnCellular() ? await CellularPermissionRequest.request() : false
		
		let conditions = ModelDownloadConditions(
			allowsCellularAccess: allowCellularAccess,
			allowsBackgroundDownloading: true
		)
		
		try? await englishGermanTranslator.downloadModelIfNeeded(with: conditions)
	}
	
	static func translate(_ text: String) async -> String? {
		await preloadModel()
		return await withCheckedContinuation { continuation in
			englishGermanTranslator.translate(text) { result, error in
				if let error = error {
					print("Error translating text: \(error)")
					continuation.resume(returning: nil)
				}
				print("Translation for: \(text) - \(result ?? "No translation")")
				continuation.resume(returning: result)
			}
		}
	}
}
