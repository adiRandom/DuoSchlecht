//
//  GameScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import Combine
import SwiftData
import SwiftUI

struct GameScreen: View {
	private let wordCount: Int?
	private let gameMode: GameMode

	@Environment(NavController.self) private var navController: NavController
	@State var gameLexemes: GameLexemes
	@State var showCloseAlert: Bool = false
	@State var points: Points
	@State var elapsedTime: Int = 0
	@State var timeAttackTimer: TimeAttackTimer? = nil
	@State var image: UnsplashImage? = nil
	@State var lexemTester: LexemTestingCoordinator = .init()

	init(wordCount: Int, gameMode: GameMode) {
		self.wordCount = wordCount
		self.gameMode = gameMode
		self.points = Points(gameMode: gameMode)
		self.gameLexemes = GameLexemes(testedLexemes: wordCount)
	}

	init(time: Int, gameMode: GameMode) {
		self.gameMode = gameMode
		self.wordCount = nil
		self.gameLexemes = GameLexemes()
		self.points = Points(gameMode: gameMode)

		self._timeAttackTimer = State(initialValue: TimeAttackTimer(time: time))
	}

	init(gameMode: GameMode) {
		self.gameMode = gameMode
		self.wordCount = nil
		self.gameLexemes = GameLexemes()
		self.points = Points(gameMode: gameMode)
	}

	private func onAnswer(gender: Gender) {
		lexemTester.onAnswer(answer: gender, lexemes: gameLexemes, points: points)
	}

	private func onFinish() {
		navController.navigateTo(data: NavPaths.EndGame(points: points))
	}

	private func loadImage(lexem: Lexem?) {
		Task { @MainActor in
			if let query = lexem?.translations[0] {
				image = try? await UnsplashService().getImage(query: query)
			}
		}
	}
	
	private func onContinue() {
		lexemTester.reset()
		gameLexemes.advance()
	}

	var body: some View {
		return Group {
			if gameLexemes.finished.not() {
				GameScreenUi(
					showCloseAlert: $showCloseAlert,
					shouldHighlightButtons: $lexemTester.highlightAnswers,
					showContinueButton: lexemTester.showContinueButton,
					timer: timeAttackTimer,
					points: points,
					gameLexemes: gameLexemes,
					gameMode: gameMode,
					onAnswer: onAnswer,
					onFinish: onFinish,
					onContinue: onContinue,
					image: image
				)
			}
		}
		.modelContainer(DatabaseManager.shared.container)
		.onChange(of: gameLexemes.currentLexem) {
			loadImage(lexem: gameLexemes.currentLexem)
			points.startTimer()
		}
		.onChange(of: gameLexemes.finished) { _, finished in
			if finished {
				onFinish()
			}
		}
		.onReceive(timeAttackTimer?.timeElapsed ?? PassthroughSubject<Void, Never>()) { _ in
			onFinish()
		}
	}
}

struct GameScreenUi: View {
	@Environment(\.dismiss) var dismiss
	@Binding var showCloseAlert: Bool
	@Binding var shouldHighlightButtons: Bool
	let showContinueButton: Bool
	let timer: TimeAttackTimer?
	let points: Points
	let gameLexemes: GameLexemes
	let gameMode: GameMode
	let onAnswer: (Gender) -> Void
	let onFinish: () -> Void
	let onContinue: () -> Void
	let image: UnsplashImage?

	var body: some View {
		return VStack(alignment: .leading) {
			GameScreenHeader(
				correctAnswers: points.correctAnswers,
				answeredQuetions: gameLexemes.currentLexemIndex,
				totalQuetions: gameLexemes.testedLexemes.count,
				gameMode: gameMode,
				timeAttackTimer: timer,
				points: points.points
			)

			if let currentLexem = gameLexemes.currentLexem {
				VStack(alignment: .center, spacing: 8.0) {
					if let image = image {
						ImageCard(imageURL: URL(string: image.url)!)
						UnsplashCredits(unsplashImage: image)
							.padding([.bottom], 4.0)
						Text(
							currentLexem.word
						)
						.font(.system(size: 20, weight: Font.Weight.semibold))
						.padding([.bottom], 64.0)
					} else {
						Text(
							currentLexem.word
						)
						.font(.system(size: 26, weight: Font.Weight.semibold))
						.padding([.bottom], 128.0)
					}

					Spacer()
					GenderButtonBar(
						correctAnswer: gameLexemes.rightAnswer,
						shouldHighlightButtons: shouldHighlightButtons
					) { gender in
						onAnswer(gender)
					}

					if showContinueButton {
						PrimaryButton("Continue") {
							onContinue()
						}.padding([.top], 16.0)
					}
				}
				.frame(maxWidth: .infinity, maxHeight: .infinity)
				.padding([.leading, .trailing], 16.0)
				.padding([.top], 128.0)
				.padding([.bottom], showContinueButton ? 54 : 128)
			}
		}
		.alert("Are you sure you want to end the game? Your score will not be saved", isPresented: $showCloseAlert) {
			Button("Cancel", role: .cancel) {}
			Button("Close", role: .destructive) {
				dismiss()
			}
		}
		.navigationBarBackButtonHidden(true)
		.showToolbar(showCloseAlert: $showCloseAlert, gameMode: gameMode) {
			onFinish()
		}
	}
}

private extension View {
	private func onXBtnPress(showCloseAlert: Binding<Bool>, gameMode: GameMode, onFinishGame: @escaping () -> Void) {
		if gameMode == .Infinite {
			onFinishGame()
		} else {
			showCloseAlert.wrappedValue = true
		}
	}

	func showToolbar(showCloseAlert: Binding<Bool>, gameMode: GameMode, onFinishGame: @escaping () -> Void) -> some View {
		let title = switch gameMode {
		case .Quick: "Quick Game"
		case .TimeAttack: "Time Attack"
		case .Infinite: "Infinite Run"
		}

		return toolbar {
			ToolbarItem(placement: .principal) {
				Text("🇩🇪 \(title)").font(.system(size: 20.0, weight: Font.Weight.medium))
			}

			ToolbarItem(placement: .navigationBarLeading) {
				Button(action: {
					onXBtnPress(showCloseAlert: showCloseAlert, gameMode: gameMode, onFinishGame: onFinishGame)
				}) {
					Image(systemName: "xmark")
						.foregroundColor(.blue)
				}
			}
		}
	}
}
