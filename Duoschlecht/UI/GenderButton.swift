//
//  GenderButton.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import datalib
import SwiftUI

private let GENDER_COLOR_MAP: [Gender: Color] = [
	.Male: .blue,
	.Female: .pink,
	.Neuter: .green
]

private let WRONG_COLOR = Color(hex: 0xb5251b)

struct GenderButton: View {
	let title: String
	let isWrongAnswer: Bool
	let gender: Gender
	let borderColor: Color
	let textColorOnClick: Color = .white
	let action: () -> Void
	let hightlight: Bool
	let revertAfterPressDelay: Double
	
	init(
		gender: Gender,
		wrongAnswer: Bool,
		highlight: Bool = false,
		revertAfterPressDelay: Double = 1.0,
		action: @escaping () -> Void
	) {
		self.title = gender.article
		self.gender = gender
		self.action = action
		self.isWrongAnswer = wrongAnswer
		self.borderColor = GENDER_COLOR_MAP[gender]!
		self.hightlight = highlight
		self.revertAfterPressDelay = revertAfterPressDelay
	}

	@State private var isPressed = false
	@State private var isClickable = true

	var backgroundPressedColor: Color {
		isWrongAnswer ? WRONG_COLOR : borderColor
	}

	var borderColorToUse: Color {
		isPressed && isWrongAnswer ? WRONG_COLOR : borderColor
	}
	
	private func onClick(){
		if isClickable.not(){
			return
		}
		
		isClickable = false
		withAnimation(.easeInOut) {
			isPressed.toggle()
		}

		DispatchQueue.main.asyncAfter(deadline: .now() + revertAfterPressDelay) {
			withAnimation {
				self.isPressed.toggle()
				isClickable = true
			}
		}
		
		action()
	}

	var body: some View {
		Button(action: self.onClick) {
			Text(title)
				.font(.system(size: 18, weight: .medium))
				.foregroundColor(isPressed || hightlight ? textColorOnClick : borderColor)
				.padding()
				.frame(maxWidth: .infinity)
				.background(isPressed || hightlight ? backgroundPressedColor : Color.clear)
				.overlay(
					RoundedRectangle(cornerRadius: 10)
						.stroke(borderColorToUse, lineWidth: 2)
				)
				.cornerRadius(10)
				.contentShape(Rectangle())
		}
		.buttonStyle(PlainButtonStyle())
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
