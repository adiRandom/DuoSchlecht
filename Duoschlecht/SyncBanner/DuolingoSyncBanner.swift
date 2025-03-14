//
//  SyncBanner.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 08.03.2025.
//

import SwiftUI

struct DuolingoSyncBanner: View {
	@State private var showDuolingoWebView: Bool = false
	@State private var showExplainer: Bool = false

	private var daysSinceLastSync: Int? {
		let lastSyncTime = UserDefaultsWrapper.lastSyncTime
		let now = Date()

		if lastSyncTime == nil {
			return nil
		}
		return Int(now.timeIntervalSince(lastSyncTime!) / (60*60*24))
	}

	private var buttonText: String {
		return daysSinceLastSync == nil ? "Connect" : "Sync"
	}

	private var label: String {
		return daysSinceLastSync == nil ? "Link your account to get your known words" : "Last sync was \(daysSinceLastSync!) days ago"
	}

	private func onButtonTap() {
		if daysSinceLastSync == nil {
			showExplainer = true
		} else {
			showDuolingoWebView = true
		}
	}

	var body: some View {
		HStack {
			VStack(alignment: .leading) {
				Image(.duolingoLogo)
					.resizable()
					.aspectRatio(contentMode: .fit)
					.frame(width: 100)
				Text(label)
					.multilineTextAlignment(.leading)
					.font(.system(size: 14))
					.frame(width: 170)
					.foregroundStyle(Color.duolingo)
			}
			.padding([.trailing], 32)
			DuolingoSmallButton(buttonText, onButtonTap)
		}
		.padding([.top, .bottom], 16)
		.padding([.leading, .trailing], 12)
		.overlay {
			RoundedRectangle(cornerRadius: 8)
				.stroke(Color.duolingo, lineWidth: 4)
		}
		.sheet(
			isPresented: $showDuolingoWebView,
			content: {
				SyncWebView(
					isPresented: $showDuolingoWebView
				)
			}
		)
		.sheet(
			isPresented: $showExplainer,
			content: {
				SyncExplainerBottomSheet {
					showExplainer = false
					showDuolingoWebView = true
				}
			}
		)
		.isHidden(daysSinceLastSync == 0)
	}
}
