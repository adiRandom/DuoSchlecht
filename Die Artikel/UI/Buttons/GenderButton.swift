//
//  GenderButton.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import SwiftUI

private let WRONG_COLOR = Color(hex: 0xb5251b)
private let CORECT_COLOR = Color(.green)

struct GenderButton: View {
	let title: String
	let isWrongAnswer: Bool
	let gender: Gender
	let borderColor: Color
	let textColorOnClick: Color = .white
	let action: () -> Void
	let hightlight: Bool
	let isClickable: Bool

	init(
		gender: Gender,
		wrongAnswer: Bool,
		highlight: Bool = false,
		isClickable: Bool = true,
		action: @escaping () -> Void
	) {
		self.title = gender.article
		self.gender = gender
		self.action = action
		self.isWrongAnswer = wrongAnswer
		self.borderColor = .accent
		self.hightlight = highlight
		self.isClickable = isClickable
	}

	@State private var isHighlighted = false
    @State private var triggerHapticFeedback: Bool = false

	var backgroundPressedColor: Color {
		isWrongAnswer ? WRONG_COLOR : CORECT_COLOR
	}

	var borderColorToUse: Color {
		isHighlighted ? backgroundPressedColor : borderColor
	}

	private func onClick() {
		if isClickable.not() {
			return
		}
        
        triggerHapticFeedback.toggle()
		action()
	}

	private func animate() {
		withAnimation(.easeInOut) {
			isHighlighted.toggle()
		}
	}

	var body: some View {
		Button(action: self.onClick) {
			Text(title)
				.font(.system(size: 18, weight: .medium))
				.foregroundColor(isHighlighted ? textColorOnClick : borderColor)
				.padding()
				.frame(maxWidth: .infinity)
				.background(isHighlighted ? backgroundPressedColor : Color.clear)
				.overlay(
					RoundedRectangle(cornerRadius: 10)
						.stroke(borderColorToUse, lineWidth: 2)
				)
				.cornerRadius(10)
				.contentShape(Rectangle())
		}
		.buttonStyle(PlainButtonStyle())
		.onChange(of: hightlight) { prevValue, newValue in
			if prevValue.not() && newValue {
				animate()
			} else {
				isHighlighted.toggle()
			}
		}
        .sensoryFeedback(isWrongAnswer ? .error : .success, trigger: triggerHapticFeedback)
	}
}

#Preview("Correct answer") {
	GenderButton(gender: .Male, wrongAnswer: false) {
		print("Button tapped!")
	}
	.padding()
}

#Preview("Wrong answer") {
	GenderButton(gender: .Male, wrongAnswer: true) {
		print("Button tapped!")
	}
	.padding()
}
