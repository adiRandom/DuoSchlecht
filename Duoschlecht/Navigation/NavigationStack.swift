//
//  NavigationStack.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftUI

struct NavStack: View {
	@State var loadingController = LoadingController()

	var body: some View {
		ZStack {
			TabView {
				Tab("Home", systemImage: "house") {
					NavScreen {
						MainScreen()
							.navigationDestination(for: NavPaths.QuickGame.self) { args in
								GameScreen(wordCount: args.wordCount, gameMode: .Quick)
									.toolbar(.hidden, for: .tabBar)
							}.navigationDestination(for: NavPaths.TimeAttack.self) { args in
								GameScreen(time: args.time, gameMode: .TimeAttack)
									.toolbar(.hidden, for: .tabBar)
							}.navigationDestination(for: NavPaths.Infinite.self) { _ in
								GameScreen(gameMode: .Infinite)
									.toolbar(.hidden, for: .tabBar)
							}.navigationDestination(for: NavPaths.EndGame.self) { navPath in
								EndGameScreen(points: navPath.points)
									.toolbar(.hidden, for: .tabBar)
							}
					}
				}
				Tab("Words", systemImage: "character.book.closed") {
					NavScreen {
						KnownWords()
							.toolbar {
								ToolbarItem(placement: .navigationBarTrailing) {
									EditButton()
								}
							}
							.navigationTitle("Known words")
					}
				}
			}
			.tint(.accent)

			if loadingController.isLoading {
				LoadingOverlay()
			}
		}
		.animation(.snappy, value: loadingController.isLoading)
		.environment(loadingController)
		.modelContainer(DatabaseManager.shared.container)
	}
}
