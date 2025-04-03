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
	@State private var didLongPress: Bool = false

	let action: () -> Void
	let label: () -> Label

	private func onPress() {
		if didLongPress {
			didLongPress = false
			return
		}
		
		action()
	}

	var body: some View {
		Button(action: onPress, label: label)
			.onLongPressGesture(minimumDuration: 1, perform: {}) { state in
				isLongPressing = state
			}
			.onChange(of: isLongPressing) { _, newValue in
				if newValue {
					didLongPress = true
					startTimer()
				} else {
					stopTimer()
				}
			}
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
