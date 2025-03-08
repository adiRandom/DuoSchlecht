//
//  GenderButtonBar.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.03.2025.
//

import SwiftUI

struct GenderButtonBar: View {
	let shouldHighlightButtons: Bool
	let correctAnswer: Gender
	let onAnswer: (Gender) -> Void

	@State var pressedBtnFor: Gender? = nil

	init(correctAnswer: Gender, shouldHighlightButtons: Bool, onAnswer: @escaping (Gender) -> Void) {
		self.correctAnswer = correctAnswer
		self.onAnswer = onAnswer
		self.shouldHighlightButtons = shouldHighlightButtons
	}

	private func onPress(gender: Gender) {
		pressedBtnFor = gender
		onAnswer(gender)
	}

	private func shouldHighlightButton(_ gender: Gender) -> Bool {
		return shouldHighlightButtons && (pressedBtnFor == gender || correctAnswer == gender)
	}

	var body: some View {
		HStack(spacing: 8) {
			GenderButton(
				gender: .Male,
				wrongAnswer: correctAnswer != .Male,
				highlight: shouldHighlightButton(.Male),
				isClickable: shouldHighlightButtons.not())
			{
				onPress(gender: .Male)
			}
			GenderButton(
				gender: .Female,
				wrongAnswer: correctAnswer != .Female,
				highlight: shouldHighlightButton(.Female),
				isClickable: shouldHighlightButtons.not())
			{
				onPress(gender: .Female)
			}
			GenderButton(
				gender: .Neuter,
				wrongAnswer: correctAnswer != .Neuter,
				highlight: shouldHighlightButton(.Neuter),
				isClickable: shouldHighlightButtons.not())
			{
				onPress(gender: .Neuter)
			}

		}.padding([.leading, .trailing], 8)
	}
}

#Preview("Button bar") {
	@State @Previewable var highlightButtons = false

	GenderButtonBar(correctAnswer: .Male, shouldHighlightButtons: highlightButtons) { _ in
		highlightButtons = true
	}
}
