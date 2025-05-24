//
//  PrimaryButton.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 08.03.2025.
//

import SwiftUI

struct PrimaryButton: View {
	let text: String
	let action: ()->Void
	let systemIcon: String?
	let width: CGFloat
	let bold: Bool

	init(
		_ text: String,
		systemIcon: String? = nil,
		width: CGFloat = 200,
		bold: Bool = false,
		_ action: @escaping ()->Void)
	{
		self.text = text
		self.action = action
		self.width = width
		self.systemIcon = systemIcon
		self.bold = bold
	}

	var body: some View {
		Button(action: {
			action()
		}) {
			if systemIcon != nil {
				Label(text, systemImage: systemIcon!)
					.foregroundStyle(Color.white)
					.frame(width: width, height: 50)
					.bold()

			} else {
				Text(text)
					.foregroundStyle(Color.white)
					.bold()
					.frame(width: width, height: 50)
			}
		}
		.buttonStyle(.borderedProminent)
		.tint(Color.accent)
		.cornerRadius(10.0)
	}
}
