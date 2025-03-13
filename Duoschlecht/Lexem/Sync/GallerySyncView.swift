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

	@ViewBuilder
	private let content: (Binding<Bool>) -> Content

	private let onSelect: () -> Void

	init(
		onSelect: @escaping (() -> Void) = {},
		@ViewBuilder _ content: @escaping (Binding<Bool>) -> Content
	) {
		self.content = content
		self.onSelect = onSelect
	}

	func processVideo(item: PhotosPickerItem?) {
		if let newItem = item {
			self.loadingController.isLoading = true

			Task {
				if let videoData = try? await newItem.loadTransferable(type: Data.self) {
					try? await SyncService().getLexemes(videoData: videoData)
				}

				await MainActor.run {
					self.loadingController.isLoading = false
					self.selectedItem = nil
				}
			}
		}
	}

	var body: some View {
		VStack {
			self.content(self.$isPresented)
				.photosPicker(isPresented: self.$isPresented, selection: self.$selectedItem)
				.onChange(of: self.selectedItem) { _, newValue in
					self.processVideo(item: newValue)
					self.onSelect()
				}
		}
	}
}
