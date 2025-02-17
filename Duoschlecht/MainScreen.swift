//
//  MainScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftData
import SwiftUI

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

private let WORDS_INCREMENT = 5
private let WORDS_DEFAULT = 10

private let TIME_INCREMENT: Int = 30 // s
private let TIME_DEFAULT: Int = 90 // s

private extension View {
	func selectorSheetForQuickGame(isPresented: Binding<Bool>, words: Binding<Int>, navController: NavController) -> some View {
		return sheet(isPresented: isPresented) {
			VStack {
				Text("How many words do you want to practice?")
					.padding([.bottom], 12.0)
				HStack(alignment: .center, spacing: 12.0) {
					Button(action: {
						if words.wrappedValue >= WORDS_INCREMENT {
							words.wrappedValue -= WORDS_INCREMENT
						}
					}) {
						Image(systemName: "minus.circle")
					}
					Text("\(words.wrappedValue)")

					Button(action: {
						words.wrappedValue += WORDS_INCREMENT
					}) {
						Image(systemName: "plus.circle")
					}
				}
				Button(action: {
					isPresented.wrappedValue = false
					navController.navigateTo(data: NavPaths.QuickGame(wordCount: words.wrappedValue))
				}) {
					Text("Start")
						.foregroundStyle(Color.white)
						.padding()
						.frame(width: 200, height: 50)
						.background(Color.blue)
						.cornerRadius(10.0)
				}.backgroundStyle(Color.blue)
			}
			.presentationDetents([.height(128.0)])
			.presentationCornerRadius(10.0)
			.presentationDragIndicator(.visible)
		}
	}

	func selectorSheetForTimeAttack(isPresented: Binding<Bool>, time: Binding<Int>, navController: NavController) -> some View {
		let seconds = time.wrappedValue % 60
		let minutes = time.wrappedValue / 60

		return sheet(isPresented: isPresented) {
			VStack {
				Text("For how long do you want to practice?")
					.padding([.bottom], 12.0)
				HStack(alignment: .center, spacing: 12.0) {
					Button(action: {
						if time.wrappedValue >= WORDS_INCREMENT {
							time.wrappedValue -= WORDS_INCREMENT
						}
					}) {
						Image(systemName: "minus.circle")
					}
					Text("\(minutes):\(seconds)")

					Button(action: {
						time.wrappedValue += WORDS_INCREMENT
					}) {
						Image(systemName: "plus.circle")
					}
				}
				Button(action: {
					isPresented.wrappedValue = false
					navController.navigateTo(data: NavPaths.TimeAttack(time: time.wrappedValue))
				}) {
					Text("Start")
						.foregroundStyle(Color.white)
						.padding()
						.frame(width: 200, height: 50)
						.background(Color.blue)
						.cornerRadius(10.0)
				}
			}
			.presentationDetents([.height(128.0)])
			.presentationCornerRadius(10.0)
			.presentationDragIndicator(.visible)
		}
	}
}
