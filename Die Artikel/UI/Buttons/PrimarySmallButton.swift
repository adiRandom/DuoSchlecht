//
//  PrimaryButton.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 08.03.2025.
//

import SwiftUI

struct PrimarySmallButton: View {
	let text: String
	let action: ()->Void
	let systemIcon: String?

	init(_ text: String, systemIcon: String? = nil, _ action: @escaping ()->Void) {
		self.text = text
		self.action = action
		self.systemIcon = systemIcon
	}

	var body: some View {
		Button(action: {
			action()
		}) {
			if systemIcon != nil {
				Label(text, systemImage: systemIcon!)
					.foregroundStyle(Color.white)
					.padding()
					.frame(height: 36)
					.background(Color.accent)
					.cornerRadius(10.0)
			} else {
				Text(text)
					.foregroundStyle(Color.white)
					.padding()
					.frame(height: 36)
					.background(Color.accent)
					.cornerRadius(10.0)
			}
		}.backgroundStyle(Color.accent)
	}
}
