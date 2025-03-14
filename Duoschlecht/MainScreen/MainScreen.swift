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

	var body: some View {
		VStack(spacing: 16.0) {
			HStack(spacing: 20) {
				GameModeButton(gameMode: .Quick) {
					selectedGameMode = .Quick
				}
				GameModeButton(gameMode: .TimeAttack) {
					selectedGameMode = .TimeAttack
				}
			}
			HStack {
				GameModeButton(gameMode: .Infinite) {
					navController.navigateTo(data: NavPaths.Infinite())
				}
			}
		}
		.padding([.leading, .trailing], 12.0)
		.selectorSheetForQuickGame(isPresented: showSelectorForQuickGame, words: $wordsForGamemode, navController: navController)
		.selectorSheetForTimeAttack(isPresented: showSelectorForTimeAttack, time: $timeForGamemode, navController: navController)
	}
}
