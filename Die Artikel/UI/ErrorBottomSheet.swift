//
//  ErrorBottomSheet.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 12.05.2025.
//
import SwiftUI

struct ErrorBottomSheet: View {
	var body: some View {
		VStack {
			Image(systemName: "exclamationmark.circle")
				.symbolRenderingMode(.palette)
				.resizable()
				.aspectRatio(contentMode: .fit)
				.foregroundStyle(.accent, .errorAccent)
				.symbolEffect(.wiggle)
				.frame(width: 32.0, height: 32.0)
				.padding(.bottom, 16.0)
				.padding(.top, 36.0)
			Text("An error has occurred.\n Please try again later.")
				.frame(alignment: .center)
				.font(.system(size: 16.0))
			Spacer()
		}
		.presentationDetents([.height(150.0)])
		.presentationDragIndicator(.visible)
	}
}
