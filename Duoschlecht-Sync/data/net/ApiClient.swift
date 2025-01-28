//
//  ApiClient.swift
//  sharelog
//
//  Created by Adrian Pascu on 01.12.2024.
//

import Foundation

internal actor ApiClient {
	private let session = URLSession.shared
	private let baseUrl: URL
	private let authToken: String
	
	static let AUTH_HEADER = "Authorization"
	static let ERROR_KEY = "error"
	
	static var shared: ApiClient?
	static var safeShared: ApiClient {
		get throws {
			guard let instance = shared else {
				throw GenericError(message: "Api client not initialized")
			}
			
			return instance
		}
	}
	
	static func initialize(baseUrl: String, authToken: String) throws {
		guard let client = ApiClient(baseUrl: baseUrl, authToken: authToken) else {
			throw GenericError(message: "Invalid base url")
		}
		
		shared = client
	}
	
	init?(baseUrl: String, authToken: String) {
		guard let url = URL(string: baseUrl) else {
			return nil
		}
		
		self.baseUrl = url
		self.authToken = authToken
	}
	
	private func applyAuth(request: inout URLRequest) {
		request.setValue(authToken, forHTTPHeaderField: ApiClient.AUTH_HEADER)
	}
	
	func post<T: Encodable, S: Decodable>(
		endpoint: String,
		body: T?,
		headers: [String: String]? = nil,
		responseType: S.Type
	) async throws -> S{
		let url = URL(string: "\(baseUrl.absoluteString)\(endpoint)")!
		var request = URLRequest(url: url)
		
		request.httpMethod = "POST"
		headers?.forEach { key, value in
			request.setValue(value, forHTTPHeaderField: key)
		}
		
		if let body = body {
			request.httpBody = try JSONEncoder().encode(body)
			request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		}
		
		applyAuth(request: &request)
		return try await performRequest(request)
	}
	
	func get<S: Decodable>(
		endpoint: String,
		headers: [String: String]? = nil,
		responseType: S.Type
	) async throws -> S{
		let url = URL(string: "\(baseUrl.absoluteString)\(endpoint)")!
		var request = URLRequest(url: url)
		
		request.httpMethod = "GET"
		headers?.forEach { key, value in
			request.setValue(value, forHTTPHeaderField: key)
		}
		
		applyAuth(request: &request)
		return try await performRequest(request)
	}
	
	func patch<T: Encodable, S: Decodable>(
		endpoint: String,
		body: T?,
		headers: [String: String]? = nil,
		responseType: S.Type
	) async throws -> S{
		let url = URL(string: "\(baseUrl.absoluteString)\(endpoint)")!
		var request = URLRequest(url: url)
		
		request.httpMethod = "PATCH"
		headers?.forEach { key, value in
			request.setValue(value, forHTTPHeaderField: key)
		}
		
		if let body = body {
			request.httpBody = try JSONEncoder().encode(body)
			request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		}
		
		applyAuth(request: &request)
		return try await performRequest(request)
	}
	
	private func performRequest<T: Decodable>(
		_ request: URLRequest
	) async throws -> T {
		let (data, response) = try await session.data(for: request)
			 
		guard let httpResponse = response as? HTTPURLResponse else {
			throw GenericError(message: "Invalid api response")
		}
							
		if !((200 ... 299).contains(httpResponse.statusCode)) {
			throw URLError(.badServerResponse)
		}
			
		// Decode the response
		let decodedData = try JSONDecoder().decode(T.self, from: data)
		return decodedData
	}
}
