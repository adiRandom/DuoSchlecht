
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
    
    var loadignText: String?
	var progress: Float?
    
	private var progressPipeCancelable: AnyCancellable?
    private var messagePipeCancelable: AnyCancellable?

	private func resetProgress() {
		progress = nil
		progressPipeCancelable?.cancel()
		progressPipeCancelable = nil
	}

    func displayProgress(from progress: CurrentValueSubject<Float, Never>, message: some Publisher<String, Never>) {
		if progressPipeCancelable != nil {
			progressPipeCancelable?.cancel()
            messagePipeCancelable?.cancel()
		}
        

		progressPipeCancelable = progress
			.receive(on: DispatchQueue.main)
			.sink { [weak self] progress in
				self?.progress = progress
			}
        
        
        messagePipeCancelable = message
            .receive(on: DispatchQueue.main)
            .sink { [weak self] text in
                self?.loadignText = text
            }
	}
}
