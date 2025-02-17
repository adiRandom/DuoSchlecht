//
//  MainScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftData
import SwiftUI

private let WORDS_DEFAULT = 10
private let TIME_DEFAULT: Int = 90 // s


struct MainScreen: View {
	@Environment(NavController.self) var navController: NavController
	@Query private var points: [Points]
	@State private var selectedGameMode: GameMode?
	@State private var wordsForGamemode: Int = WORDS_DEFAULT
	@State private var timeForGamemode: Int = TIME_DEFAULT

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

	var body: some View {
		VStack(spacing: 16.0) {
			GameModeButton(gameMode: .Quick) {
				selectedGameMode = .Quick
			}
			GameModeButton(gameMode: .TimeAttack) {
				selectedGameMode = .TimeAttack
			}
			GameModeButton(gameMode: .Infinite) {
				navController.navigateTo(data: NavPaths.Infinite())
			}
		}
		.padding([.leading, .trailing], 12.0)
		.selectorSheetForQuickGame(isPresented: showSelectorForQuickGame, words: $wordsForGamemode, navController: navController)
		.selectorSheetForTimeAttack(isPresented: showSelectorForTimeAttack, time: $timeForGamemode, navController: navController)
	}
}


