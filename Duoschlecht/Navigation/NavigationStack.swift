//
//  NavigationStack.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftUI
import datalib

struct NavStack: View {
	@State var navController = NavController()

	var body: some View {
		NavigationStack(path: $navController.path) {
			MainScreen()
				.navigationDestination(for: NavPaths.QuickGame.self) { _ in
					GameScreen(count: 10, gameMode: .Quick)
				}.navigationDestination(for: NavPaths.TimeAttack.self) { _ in
					GameScreen(count: 10, gameMode: .TimeAttack)
				}.navigationDestination(for: NavPaths.Infinite.self) { _ in
					GameScreen(count: 10, gameMode: .Infinite)
				}.navigationDestination(for: NavPaths.EndGame.self){ navPath in
					EndGameScreen(points: navPath.points)
				}
		}
		.environment(navController)
		.modelContainer(DatabaseManager.shared.container)
	}
}
