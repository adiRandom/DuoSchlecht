//
//  AdvanceDetectionRequester.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 17.05.2025.
//
import SwiftUI
import Combine

@Observable
class AdvanceDetectionRequester{
	var presentRequest: Bool
	private let response: PassthroughSubject<Bool, Never> = .init()
	
	init() {
		self.presentRequest = false
	}
	
	func request() {
		presentRequest = true
	}
	
	func respond(_ result: Bool) {
		presentRequest = false
		response.send(result)
	}
	
	func awaitResponse() async -> Bool {
		return await response.sinkFirst()
	}
}
