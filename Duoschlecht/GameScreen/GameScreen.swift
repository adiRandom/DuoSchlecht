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
	@Query private var lexemes: [Lexem]
	@State var gameLexemes: GameUiState
	@State var showCloseAlert: Bool = false
	@State var points: Points
	@State var elapsedTime: Int = 0
	@State var timeAttackTimer: TimeAttackTimer? = nil
	@State var image: UnsplashImage?

	init(wordCount: Int, gameMode: GameMode) {
		self.wordCount = wordCount
		self.gameMode = gameMode
		self.points = Points(gameMode: gameMode)
		self.gameLexemes = .init()
	}

	init(time: Int, gameMode: GameMode) {
		self.gameMode = gameMode
		self.wordCount = nil
		self.gameLexemes = .init()
		self.points = Points(gameMode: gameMode)

		self._timeAttackTimer = State(initialValue: TimeAttackTimer(time: time))
	}

	init(gameMode: GameMode) {
		self.gameMode = gameMode
		self.wordCount = nil
		self.gameLexemes = .init()
		self.points = Points(gameMode: gameMode)
	}

	private func onAnswer(gender: Gender) {
		let isCorrectAnswer = gameLexemes.testAnswer(gender: gender)
		points.awardPoints(isCorrectAnswer: isCorrectAnswer)
	}

	private func onFinish() {
		navController.navigateTo(data: NavPaths.EndGame(points: points))
	}

	private func loadImage(lexem: Lexem?) {
		Task { @MainActor in
			if let query = lexem?.translations {
				image = try? await UnsplashService().getImage(query: query)
			}
		}
	}

	var body: some View {
		return Group {
			if gameLexemes.finished.not() {
				GameScreenUi(
					showCloseAlert: $showCloseAlert,
					timer: timeAttackTimer,
					points: points,
					uiState: gameLexemes,
					gameMode: gameMode,
					onAnswer: onAnswer,
					onFinish: onFinish,
					image: image
				)
			}
		}
		.modelContainer(DatabaseManager.shared.container)
		.onChange(of: lexemes, initial: true) {
			gameLexemes = getGameUiState()
		}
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

	private func getGameUiState() -> GameUiState {
		let lexemCount = wordCount ?? lexemes.count
		let randomLexems = lexemes.isEmpty ? [] : (0 ..< lexemCount).map { _ in lexemes.randomElement()! }
		return GameUiState(testedLexemes: randomLexems)
	}
}

struct GameScreenUi: View {
	@Environment(\.dismiss) var dismiss
	@Binding var showCloseAlert: Bool
	let timer: TimeAttackTimer?
	let points: Points
	let uiState: GameUiState
	let gameMode: GameMode
	let onAnswer: (Gender) -> Void
	let onFinish: () -> Void
	let image: UnsplashImage?

	var body: some View {
		return VStack(alignment: .leading) {
			GameScreenHeader(
				correctAnswers: uiState.correctAnswers,
				answeredQuetions: uiState.currentLexemIndex,
				totalQuetions: uiState.testedLexemes.count,
				gameMode: gameMode,
				timeAttackTimer: timer,
				points: points.points
			)

			if let currentLexem = uiState.currentLexem {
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
					
					GenderButton(
						gender: .Male,
						wrongAnswer: uiState.isRightAnswer[.Male]!.not(),
						highlight: uiState.highlightCorrectAnswer && uiState.isRightAnswer[.Male]!,
						revertAfterPressDelay: ANSWER_DELAY
					) {
						onAnswer(.Male)
					}
					GenderButton(
						gender: .Female,
						wrongAnswer: uiState.isRightAnswer[.Female]!.not(),
						highlight: uiState.highlightCorrectAnswer && uiState.isRightAnswer[.Female]!,
						revertAfterPressDelay: ANSWER_DELAY
					) {
						onAnswer(.Female)
					}
					GenderButton(
						gender: .Neuter,
						wrongAnswer: uiState.isRightAnswer[.Neuter]!.not(),
						highlight: uiState.highlightCorrectAnswer && uiState.isRightAnswer[.Neuter]!,
						revertAfterPressDelay: ANSWER_DELAY
					) {
						onAnswer(.Neuter)
					}
				}
				.frame(maxWidth: .infinity, maxHeight: .infinity)
				.padding([.leading, .trailing], 16.0)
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

#Preview {
	GameScreen(wordCount: 10, gameMode: .Quick)
		.modelContainer(previewDatabsaeContainer)
}
