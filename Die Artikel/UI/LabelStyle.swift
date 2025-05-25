//
//  LabelStyle.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 25.05.2025.
//

import SwiftUI

struct TrailingIconLabelStyle: LabelStyle {
	func makeBody(configuration: Configuration) -> some View {
		HStack {
			configuration.title
			configuration.icon
		}
	}
}
