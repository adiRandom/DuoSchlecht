//
//  MainScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import Foundation
import SwiftData
import SwiftUI

struct MainScreen: View {
	@Environment(NavController.self) var navController: NavController
	@Query private var points: [Points]
	@Query(Lexem.getAllDescriptor()) private var knownLexemes: [Lexem]
	@State private var selectedGameMode: GameMode?
	@State private var wordsForGamemode: Int = UserDefaultsWrapper.words
	@State private var timeForGamemode: Int = UserDefaultsWrapper.lastTime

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

	private var grayscaleAmount: Double {
		return knownLexemes.count == 0 ? 1 : 0
	}

	var body: some View {
		VStack(spacing: 16.0) {
			SyncBanner(knownLexemes: knownLexemes)
				.padding(.bottom, 16)
			Spacer()
			HStack(spacing: 20) {
				GameModeButton(gameMode: .Quick) {
					if knownLexemes.count == 0 {
						return
					}

					selectedGameMode = .Quick
				}.grayscale(grayscaleAmount)
				GameModeButton(gameMode: .TimeAttack) {
					if knownLexemes.count == 0 {
						return
					}

					selectedGameMode = .TimeAttack
				}.grayscale(grayscaleAmount)
			}
			HStack {
				GameModeButton(gameMode: .Infinite) {
					if knownLexemes.count == 0 {
						return
					}

					navController.navigateTo(data: NavPaths.Infinite())
				}.grayscale(grayscaleAmount)
			}
			Spacer()
		}
		.padding(.top)
		.padding([.leading, .trailing], 12.0)
		.selectorSheetForQuickGame(isPresented: showSelectorForQuickGame, words: $wordsForGamemode, navController: navController)
		.selectorSheetForTimeAttack(isPresented: showSelectorForTimeAttack, time: $timeForGamemode, navController: navController)
	}
}
