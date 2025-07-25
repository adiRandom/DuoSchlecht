//
//  MainScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import CarouselStack
import Foundation
import SwiftData
import SwiftUI

let GAME_MODE_IMAGES: [GameMode: ImageResource] = [
    .Quick: .translate,
    .Infinite: .infinite,
    .TimeAttack: .timer
]

let GAME_MODE_TITLE: [GameMode: String] = [
    .Quick: "Quick Game",
    .Infinite: "Infinite",
    .TimeAttack: "Time Attack"
]

let GAME_MODE_GRADIENT: [GameMode: LinearGradient] = [
    .Quick: LinearGradient(
        gradient: Gradient(
            colors: [
                Color(hex: 0xFFC20A),
                Color(hex: 0x721616)
            ]
        ),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    ),
    .TimeAttack: LinearGradient(
        gradient: Gradient(
            colors: [
                Color(hex: 0xA5FFFF),
                Color(hex: 0xF0C839)
            ]
        ),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    ),
    .Infinite: LinearGradient(
        gradient: Gradient(
            colors: [
                Color(hex: 0x4BEE5B),
                Color(hex: 0x4A61AC)
            ]
        ),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
]

struct MainScreen: View {
    @Environment(NavController.self) var navController: NavController
    @State private var displaiedGameMode: GameMode = .Quick
    @Query(Lexem.getAllDescriptor()) private var knownLexemes: [Lexem]
    @State private var selectedGameMode: GameMode?
    @State private var wordsForGamemode: Int = UserDefaultsWrapper.words
    @State private var timeForGamemode: Int = UserDefaultsWrapper.lastTime
    @State private var knownWordsOnly: Bool = UserDefaultsWrapper.knownWordsOnly

    private var showSelectorForQuickGame: Binding<Bool> {
        Binding {
            selectedGameMode == .Quick
        } set: { newValue in
            selectedGameMode = newValue ? .Quick : nil
        }
    }

    private var showSelectorForTimeAttack: Binding<Bool> {
        Binding {
            selectedGameMode == .TimeAttack
        } set: { newValue in
            selectedGameMode = newValue ? .TimeAttack : nil
        }
    }

    private var canEnterGame: Bool {
        return knownLexemes.count > 0 || knownWordsOnly.not()
    }

    var body: some View {
        VStack {
            SyncBanner(knownLexemes: knownLexemes)
                .padding(.bottom, 24)
                .padding([.leading, .trailing], 16)

            Text(GAME_MODE_TITLE[displaiedGameMode]!)
                .font(.custom("Michroma", size: 40))
                .foregroundStyle(.white)
                .padding(.bottom, 36)
            HighScoreLabel(gameMode: displaiedGameMode)

            CarouselStack(
                GameMode.list(),
                initialIndex: 0
            ) { gameMode in
                HStack {
                    VStack {
                        Spacer()
                        Image(GAME_MODE_IMAGES[gameMode]!)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 192, height: 192)
                        Spacer()
                    }
                }
                .padding([.leading, .trailing], 16)
            }
            .onCarousel { ctx in withAnimation(.smooth) { displaiedGameMode = GameMode.list()[ctx.index] }}

            Spacer()

            HStack(spacing: 0) {
                ToggleIconButton(
                    unselectedColor: Color(hex: 0x9A2525),
                    selectedColor: .accent,
                    unselectedIcon: "🧠",
                    selectedIcon: "📚",
                    hint: knownWordsOnly ? "Known Words" : "All Words",
                    isSelected: $knownWordsOnly
                )
                PrimaryButton("Start Game", width: 142) {
                    withAnimation {
                        if displaiedGameMode == .Infinite {
                            navController.navigateTo(data: NavPaths.Infinite(knownWordsOnly: knownWordsOnly))
                        } else {
                            selectedGameMode = displaiedGameMode
                        }
                    }
                }.disabled(canEnterGame.not())
                VStack {}
                    .frame(width: 112)
            }
            .padding(.bottom, 4)

            Button(action: {
                navController.navigateTo(data: NavPaths.KnownWords())
            }) {
                Label("My Words", systemImage: "character.book.closed")
                    .frame(minWidth: 128, minHeight: 32)
            }
            .foregroundStyle(.white)
            .background(.errorAccent)
            .clipShape(.rect(cornerRadius: 10))
            .buttonStyle(.bordered)
        }
        .padding(.top, 64)
        .padding([.bottom], 48)
        .padding([.trailing, .leading], 16.0)
        .background(content: { GAME_MODE_GRADIENT[displaiedGameMode]! })
        .ignoresSafeArea(.all)
        .selectorSheetForQuickGame(isPresented: showSelectorForQuickGame, words: $wordsForGamemode, navController: navController, knownWordsOnly: knownWordsOnly)
        .selectorSheetForTimeAttack(isPresented: showSelectorForTimeAttack, time: $timeForGamemode, navController: navController, knownWordsOnly: knownWordsOnly)
        .onChange(of: knownWordsOnly) { _, newValue in
            UserDefaultsWrapper.knownWordsOnly = newValue
        }
    }
}
