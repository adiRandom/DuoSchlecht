//
//  ContentView.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 19.01.2025.
//

import SwiftData
import SwiftUI

struct ContentView: View {
	var body: some View {
		NavStack()
			.modelContainer(DatabaseManager.shared.container)
			.onAppear{
				AddonManager.shared.markUserAsBeginUser()
			}
	}
}

#Preview {
	NavStack()
		.modelContainer(previewDatabsaeContainer)
}
