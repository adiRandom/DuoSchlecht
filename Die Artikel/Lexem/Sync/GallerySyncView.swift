//
//  SyncView.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 12.03.2025.
//

import PhotosUI
import SwiftUI

struct GallerySyncView<Content: View>: View {
	@Environment(LoadingController.self) var loadingController: LoadingController
	@State private var selectedItem: PhotosPickerItem?
	@State private var isPresented: Bool = false

	let onImportDone: ([Lexem]?) -> Void

	@ViewBuilder
	private let content: (Binding<Bool>) -> Content

	private let onSelect: () -> Void

	init(
		onSelect: @escaping (() -> Void) = {},
		onImportDone: @escaping ([Lexem]?) -> Void,
		@ViewBuilder _ content: @escaping (Binding<Bool>) -> Content
	) {
		self.content = content
		self.onSelect = onSelect
		self.onImportDone = onImportDone
	}

	func processVideo(item: PhotosPickerItem?) {
		if let newItem = item {
			let syncService = SyncService()

			self.loadingController.isLoading = true
			self.loadingController.displayProgress(from: syncService.videoProgress)

			Task {
				let lexemes = try? await syncService.getLexemes(media: newItem)

				await MainActor.run {
					self.loadingController.isLoading = false
					self.selectedItem = nil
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
					self.processVideo(item: newValue)
					self.onSelect()
				}
		}
	}
}
