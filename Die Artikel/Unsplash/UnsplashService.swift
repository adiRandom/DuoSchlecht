//
//  Unsplashed.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.03.2025.
//
import Networking

struct UnsplashService {
	static var shared: UnsplashService? = try? UnsplashService()
	private let apiClient: DuoschlechtApiClient
		
	private init() throws {
		guard let apiClient = DuoschlechtApiClient(baseUrl: "https://api-coavjrrevq-ew.a.run.app", authToken: nil) else {
			throw GenericError(message: "Failed to init unsplash api client")
		}
		
		self.apiClient = apiClient
	}
	
	func getImage(lexem: Lexem) async -> UnsplashImage? {
		let translatedQuery = await TranslationService.translate(lexem.word) ?? lexem.translations[0]
		let urlEncodedQuery = translatedQuery.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed)
		do{
			return try await apiClient.get(endpoint: "/image?q=\(urlEncodedQuery)", responseType: UnsplashImage.self)
		} catch{
			print(error)
			return nil
		}
	}
}
