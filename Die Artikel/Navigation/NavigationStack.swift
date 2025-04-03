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
								GameScreen(wordCount: args.wordCount, gameMode: .Quick, knownWordsOnly: args.knownWordsOnly)
									.toolbar(.hidden, for: .tabBar)
							}.navigationDestination(for: NavPaths.TimeAttack.self) { args in
								GameScreen(time: args.time, gameMode: .TimeAttack, knownWordsOnly: args.knownWordsOnly)
									.toolbar(.hidden, for: .tabBar)
							}.navigationDestination(for: NavPaths.Infinite.self) { args in
								GameScreen(gameMode: .Infinite, knownWordsOnly: args.knownWordsOnly)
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
				LoadingOverlay(progress: loadingController.progress)
			}
		}
		.animation(.snappy, value: loadingController.isLoading)
		.environment(loadingController)
		.modelContainer(DatabaseManager.shared.container)
	}
}
