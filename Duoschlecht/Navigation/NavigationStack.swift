//
//  NavigationStack.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import datalib
import SwiftUI

struct NavStack: View {
	@State var navController = NavController()

	var body: some View {
		NavigationStack(path: $navController.path) {
			MainScreen()
				.navigationDestination(for: NavPaths.QuickGame.self) { args in
					GameScreen(wordCount: args.wordCount, gameMode: .Quick)
				}.navigationDestination(for: NavPaths.TimeAttack.self) { args in
					GameScreen(time: args.time, gameMode: .TimeAttack)
				}.navigationDestination(for: NavPaths.Infinite.self) { _ in
					GameScreen(gameMode: .Infinite)
				}.navigationDestination(for: NavPaths.EndGame.self) { navPath in
					EndGameScreen(points: navPath.points)
				}
		}
		.environment(navController)
		.modelContainer(DatabaseManager.shared.container)
	}
}
