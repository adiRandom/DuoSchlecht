//
//  LoadingController.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 02.03.2025.
//
import Combine
import SwiftUI

@Observable
class LoadingController {
	var isLoading: Bool = false {
		didSet {
			if isLoading.not() {
				resetProgress()
			}
		}
	}

	var progress: Float?
	private var progressPipeCancelable: AnyCancellable?

	private func resetProgress() {
		progress = nil
		progressPipeCancelable?.cancel()
		progressPipeCancelable = nil
	}

	func displayProgress(from progress: CurrentValueSubject<Float, Never>) {
		if progressPipeCancelable != nil {
			progressPipeCancelable?.cancel()
		}

		progressPipeCancelable = progress
			.receive(on: DispatchQueue.main)
			.sink { progress in
				self.progress = progress
			}
	}
}
