//
//  NavigationStack.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftUI

struct NavStack: View {
	@State var navController = NavController()

	var body: some View {
		NavigationStack(path: $navController.path) {
			MainScreen()
				.navigationDestination(for: NavPaths.QuickGame.self) { _ in
					GameScreen()
				}
		}
		.environment(navController)
	}
}
