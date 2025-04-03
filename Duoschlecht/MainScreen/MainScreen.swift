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

	private var grayscaleAmount: Double {
		return knownLexemes.count == 0 && knownWordsOnly ? 1 : 0
	}
	
	private var canEnterGame: Bool{
		return knownLexemes.count  > 0 || knownWordsOnly.not()
	}

	var body: some View {
		VStack(spacing: 16.0) {
			SyncBanner(knownLexemes: knownLexemes)
				.padding(.bottom, 16)
			Picker("What words to include", selection: $knownWordsOnly) {
				Text("📚 Known Words").tag(true)
				Text("🧠 All Words").tag(false)
			}
			.frame(width: 250)
			.colorMultiply(.accent)
			.pickerStyle(.segmented)
			.padding(.bottom)
			
			Spacer()
			HStack(spacing: 20) {
				GameModeButton(gameMode: .Quick) {
					if canEnterGame.not() {
						return
					}

					selectedGameMode = .Quick
				}.grayscale(grayscaleAmount)
				GameModeButton(gameMode: .TimeAttack) {
					if canEnterGame.not() {
						return
					}

					selectedGameMode = .TimeAttack
				}.grayscale(grayscaleAmount)
				
			}

			HStack {
				GameModeButton(gameMode: .Infinite) {
					if canEnterGame.not() {
						return
					}

					navController.navigateTo(
						data: NavPaths.Infinite(
							knownWordsOnly: knownWordsOnly
						)
					)
				}.grayscale(grayscaleAmount)
			}
			Spacer()
		}
		.padding(.top)
		.padding([.leading, .trailing], 12.0)
		.selectorSheetForQuickGame(isPresented: showSelectorForQuickGame, words: $wordsForGamemode, navController: navController, knownWordsOnly: knownWordsOnly)
		.selectorSheetForTimeAttack(isPresented: showSelectorForTimeAttack, time: $timeForGamemode, navController: navController, knownWordsOnly: knownWordsOnly)
		.onChange(of: knownWordsOnly) { _, newValue in
			UserDefaultsWrapper.knownWordsOnly = newValue
		}
	}
}
