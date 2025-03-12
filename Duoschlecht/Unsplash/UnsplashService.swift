//
//  Unsplashed.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.03.2025.
//
import Networking

struct UnsplashService {
	private let apiClient: DuoschlechtApiClient
	
	init() throws {
		guard let apiClient = DuoschlechtApiClient(baseUrl: "https://api-coavjrrevq-ew.a.run.app", authToken: nil) else{
			throw GenericError(message: "Failed to init unsplash api client")
		}
		
		self.apiClient = apiClient
	}
	
	func getImage(query: String) async -> UnsplashImage? {
		return try? await apiClient.get(endpoint: "/image?q=\(query)", responseType: UnsplashImage.self)
	}
}
