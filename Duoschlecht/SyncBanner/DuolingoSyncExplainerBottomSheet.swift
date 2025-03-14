//
//  ExlainerBottomSheet.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 08.03.2025.
//

import SwiftUI

let socialLoginText = "Unfortunatelly we don't support social login. If your account is creted using Google / Facebook / Apple sign in, you can enter your email in the duolingo app from the settings page then you ca use Forget Password to set a password. Don't worry, the social login will still work after wards"

struct SyncExplainerBottomSheet: View {
	let onContinue: () -> Void

	var body: some View {
		VStack(spacing: 12) {
			HStack {
				Image(.duolingoIcon)
					.resizable()
					.frame(width: 64, height: 64)
				Image(systemName: "arrow.left.arrow.right")
					.resizable()
					.frame(width: 32, height: 32)
					.foregroundStyle(.white)
					.padding([.leading, .trailing], 8)
				Image(.appIcon)
					.resizable()
					.frame(width: 64, height: 64)
					.clipShape(RoundedRectangle(cornerRadius: 8))
			}
			.padding([.top], 12)
			.padding([.bottom], 24)

			HStack(spacing: 8) {
				Image(systemName: "info.circle")
					.resizable()
					.frame(width: 24, height: 24)
					.foregroundStyle(Color.accent)
				Text("We'll open the Duolingo website for you. All you have to do is log in and we'll take care of the rest for you")
					.font(.system(size: 16))
			}

			HStack(spacing: 8) {
				Image(systemName: "lock.circle")
					.resizable()
					.frame(width: 24, height: 24)
					.foregroundStyle(Color.accent)
				Text("Don't worry, we don't store any data off your device. Your account and your data are 100% safe")
					.font(.system(size: 16))
			}

			// TODO: Add link to social login guide
			HStack(spacing: 8) {
				Image(systemName: "person.crop.circle")
					.resizable()
					.frame(width: 24, height: 24)
					.foregroundStyle(Color.accent)
				Text("Unfortunatelly we don't support social login. If your account is creted using Google / Facebook / Apple sign in, click here for more info.")
					.font(.system(size: 16))
			}
			.padding([.bottom], 16)

			PrimaryButton("Continue", onContinue)
		}
		.padding([.leading, .trailing], 16.0)
		.presentationDetents([.height(400.0)])
		.presentationCornerRadius(10.0)
		.presentationDragIndicator(.visible)
	}
}
