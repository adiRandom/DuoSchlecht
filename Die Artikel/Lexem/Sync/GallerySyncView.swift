//
//  SyncView.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 12.03.2025.
//

import Combine
import PhotosUI
import SwiftUI

struct GallerySyncView<Content: View>: View {
	@Environment(LoadingController.self) var loadingController: LoadingController

	@State private var selectedItem: PhotosPickerItem?
	@State private var isPresented: Bool = false
	@State private var advanceRecognitionRequester: AdvanceDetectionRequester = .init()

	let onImportDone: ([Lexem]?) -> Void

	@ViewBuilder
	private let content: (Binding<Bool>) -> Content

	private let onStartAnalysis: () -> Void

	init(
        onStartAnalysis: @escaping (() -> Void) = {},
		onImportDone: @escaping ([Lexem]?) -> Void,
		@ViewBuilder _ content: @escaping (Binding<Bool>) -> Content
	) {
		self.content = content
		self.onStartAnalysis = onStartAnalysis
		self.onImportDone = onImportDone
	}

	private func requestAdvanceDetection() async -> Bool {
		advanceRecognitionRequester.request()
		return await advanceRecognitionRequester.awaitResponse()
	}

	@MainActor
    private func displayLoading(from: CurrentValueSubject<Float, Never>, message: any Publisher<String, Never>) {
		loadingController.isLoading = true
		loadingController.displayProgress(from: from, message: message)
        onStartAnalysis()
	}

	private func processMedia(item: PhotosPickerItem?) {
		self.selectedItem = nil

		if let newItem = item {
			let syncService = SyncService()

			Task {
				let lexemes = try? await syncService.getLexemes(
					media: newItem,
					onRequestAdvanceDetection: requestAdvanceDetection,
					displayLoading: displayLoading
				)

				await MainActor.run {
					self.loadingController.isLoading = false
					self.onImportDone(lexemes)
				}
			}
            
            
		}
	}

	var body: some View {
		VStack {
			self.content(self.$isPresented)
				.photosPicker(
					isPresented: self.$isPresented,
					selection: self.$selectedItem,
					matching: .any(of: [.videos, .images])
				)
				.onChange(of: self.selectedItem) { _, newValue in
					self.processMedia(item: newValue)
				}
		}
		.sheet(isPresented: $advanceRecognitionRequester.presentRequest) {
			AdvanceRecognitionSheet { response in
				advanceRecognitionRequester.respond(response)
			}
		}
	}
}
