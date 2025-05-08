//
//  ContentView.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 19.01.2025.
//

import SwiftData
import SwiftUI

struct ContentView: View {
	@State var displayCellularRequest: Bool = false
	
	private func onLoad(){
		AddonManager.shared.markUserAsBeginUser()
		
		Task{
			await TranslationService.preloadModel()
		}
	}

	var body: some View {
		NavStack()
			.modelContainer(DatabaseManager.shared.container)
			.onAppear {
				onLoad()
			}
			.alert("For a better experience we need to download some additional data from the internet (~30Mb)", isPresented: $displayCellularRequest) {
				Button("Allow Cellular") {
					CellularPermissionRequest.onCompolete(true)
					displayCellularRequest = false
				}
				Button("Use Wi-Fi Only") {
					CellularPermissionRequest.onCompolete(true)
					displayCellularRequest = false
				}
			}
			.onReceive(CellularPermissionRequest.requestQueue) {
				displayCellularRequest = true
			}
	}
}

#Preview {
	NavStack()
		.modelContainer(previewDatabsaeContainer)
}
