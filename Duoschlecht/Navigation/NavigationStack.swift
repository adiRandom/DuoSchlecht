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
					GameScreen(gameMode: .Quick)
				}.navigationDestination(for: NavPaths.TimeAttack.self) { _ in
					GameScreen(gameMode: .TimeAttack)
				}.navigationDestination(for: NavPaths.Infinite.self) { _ in
					GameScreen(gameMode: .Infinite)
				}
		}
		.environment(navController)
	}
}
