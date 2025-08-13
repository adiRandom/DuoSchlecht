//
//  AdvanceRecognitionSheet.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 17.05.2025.
//

import DotLottie
import SwiftUI

struct AdvanceRecognitionSheet: View {
	let onContinue: (Bool) -> Void

	var body: some View {
		VStack {
			ZStack {
				Image(.gradient)
					.resizable()
					.scaledToFill()
					.frame(maxWidth: .infinity)
					.frame(height: 142.0)
					.clipped()
				DotLottieAnimation(fileName: "target", config: AnimationConfig(
					autoplay: true,
					speed: 1
				)).view()
					.frame(width: 142, height: 142.0)
			}
			.frame(height: 142.0)
			.frame(maxWidth: .infinity)

			Text("Advance Recognition Mode")
				.font(.title)
				.padding([.bottom], 8.0)
			Text("If your video has lots of fast motion, Advance Recognition might improvde the word detection accuracy.\n\nIt will however take longer to process the video")
				.font(.system(size: 16))
				.padding([.leading, .trailing], 16.0)
				.padding([.bottom], 16.0)

			PrimaryButton("Use Advance Recognition Mode", width: 250.0, bold: true) {
				onContinue(true)
			}
			.padding(.bottom, 8.0)

			Button("Use Regular Detection Mode") {
				onContinue(false)
            }.foregroundStyle(.accent)
			
			Spacer()
		}
        .presentationBackground(.sheetBackground)
		.presentationDetents([.height(440)])
	}
}
