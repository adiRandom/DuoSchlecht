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
                    .navigationDestination(for: NavPaths.KnownWords.self) { _ in
                        KnownWords()
                            .toolbar {
                                ToolbarItem(placement: .navigationBarTrailing) {
                                    EditButton()
                                }
                            }
                            .navigationTitle("Known words")
                    }
            }

            if loadingController.isLoading {
                LoadingOverlay(
                    progress: loadingController.progress,
                    message: loadingController.loadignText ?? ""
                )
            }
        }
        .onChange(of: loadingController.isLoading){_, new in
            print("Hello, World! \(new)")
        }
        .accentColor(.accent)
        .ignoresSafeArea(.container)
        .padding(0)
        .animation(.snappy, value: loadingController.isLoading)
        .environment(loadingController)
        .modelContainer(DatabaseManager.shared.container)
    }
}
