//
//  NavScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.03.2025.
//

import SwiftUI

struct NavScreen<Content: View>: View {
	@State var navController = NavController()

	@ViewBuilder
	var content: () -> Content

	var body: some View {
		NavigationStack(path: $navController.path) {
			content()
		}
		.environment(navController)
	}
}
