//
//  ViewModifier.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 08.03.2025.
//
import SwiftUI

extension View {
	func isHidden(_ hidden: Bool) -> some View {
		self.opacity(hidden ? 0 : 1)
			.frame(width: hidden ? 0 : nil, height: hidden ? 0 : nil)
	}

	func navigationTitle(_ title: String?) -> some View {
		self.navigationTitle(Text(title ?? ""))
	}
}
