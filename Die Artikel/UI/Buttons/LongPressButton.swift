//
//  LongPressButton.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 03.04.2025.
//

import Foundation
import SwiftUI

struct LongPressButton<Label>: View where Label: View {
	@State private var isLongPressing = false
	@State private var timer: Timer? = nil

	let action: () -> Void
	let label: () -> Label

	private func onPress() {
		action()
	}

	var body: some View {
		Button(action: onPress, label: label)
			.simultaneousGesture(
				LongPressGesture(minimumDuration: 0.5)
					.onEnded { _ in
						// Start repeating when long pressed
						startTimer()
					}
			)
			.gesture(
				DragGesture(minimumDistance: 0)
					.onEnded { _ in
						// Stop when finger lifts
						stopTimer()
					}
			)
			.onDisappear {
				stopTimer()
			}
	}

	private func startTimer() {
		timer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { _ in
			action()
		}
	}

	private func stopTimer() {
		timer?.invalidate()
		timer = nil
	}
}
