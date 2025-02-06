//
//  ContentView.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 19.01.2025.
//

import datalib
import SwiftData
import SwiftUI

struct ContentView: View {
	var body: some View {
		NavStack()
			.modelContainer(DatabaseManager.shared.container)
	}
}

struct NavStack: View {
	var body: some View {
		NavigationStack {
			GameScreen()
		}
	}
}

#Preview {
	NavStack()
		.modelContainer(previewDatabsaeContainer)
}
