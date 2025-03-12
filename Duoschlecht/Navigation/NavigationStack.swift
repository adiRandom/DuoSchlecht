//
//  NavigationStack.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftUI

struct NavStack: View {
	@State var navController = NavController()
	@State var loadingController = LoadingController()

	var body: some View {
		ZStack {
			NavigationStack(path: $navController.path) {
				TabView {
					Tab("Home", systemImage: "house") {
						MainScreen()
					}
					Tab("Words", systemImage: "character.book.closed") {
						KnwonWords()
					}
				}
				.tint(.accent)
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

			if loadingController.isLoading {
				LoadingOverlay()
			}
		}
		.animation(.snappy, value: loadingController.isLoading)
		.environment(loadingController)
		.environment(navController)
		.modelContainer(DatabaseManager.shared.container)
	}
}
