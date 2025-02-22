//
//  GameScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import datalib
import SwiftData
import SwiftUI

struct GameScreen: View {
	private let wordCount: Int?
	private let time: Int?
	private let gameMode: GameMode

	@Environment(NavController.self) private var navController: NavController
	@Query private var lexemes: [Lexem]
	@State var gameLexemes: GameUiState
	@State var showCloseAlert: Bool = false
	@State var points: Points

	init(wordCount: Int, gameMode: GameMode) {
		self.wordCount = wordCount
		self.time = nil
		self.gameMode = gameMode
		self.points = Points(gameMode: gameMode)
		self.gameLexemes = .init()
	}

	init(time: Int, gameMode: GameMode) {
		self.gameMode = gameMode
		self.wordCount = nil
		self.time = time
		self.gameLexemes = .init()
		self.points = Points(gameMode: gameMode)
	}

	init(gameMode: GameMode) {
		self.gameMode = gameMode
		self.wordCount = nil
		self.time = nil
		self.gameLexemes = .init()
		self.points = Points(gameMode: gameMode)
		
		
		print("Hello")
	}

	private func onAnswer(gender: Gender) {
		let isCorrectAnswer = gameLexemes.testAnswer(gender: gender)
		points.awardPoints(isCorrectAnswer: isCorrectAnswer)
	}

	private func onFinish(points: Points) {
		// TODO: This is called with quick for infinite (and maybe time attack :shrug) but with correct points value
		navController.navigateTo(data: NavPaths.EndGame(points: points))
	}

	private struct FinishOnChangeState: Equatable {
		let points: Points
		let finished: Bool
	}

	var body: some View {
		let finishOnChangeState = FinishOnChangeState(
			points: points, finished: gameLexemes.finished
		)

		return Group {
			if gameLexemes.finished.not() {
				GameScreenUi(
					showCloseAlert: $showCloseAlert,
					time: time,
					points: points,
					uiState: gameLexemes,
					gameMode: gameMode,
					onAnswer: onAnswer,
					onFinish: onFinish
				)
			}
		}
		.modelContainer(DatabaseManager.shared.container)
		.onChange(of: lexemes, initial: true) {
			gameLexemes = getGameUiState()
		}
		.onChange(of: gameLexemes.currentLexem) {
			points.startTimer()
		}
		.onChange(of: finishOnChangeState) { _, newState in
			if newState.finished {
				onFinish(points: newState.points)
			}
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
	let time: Int?
	let points: Points
	let uiState: GameUiState
	let gameMode: GameMode
	let onAnswer: (Gender) -> Void
	let onFinish: (Points) -> Void

	var body: some View {
		return VStack(alignment: .leading) {
			Header(
				correctAnswers: uiState.correctAnswers,
				answeredQuetions: uiState.currentLexemIndex,
				totalQuetions: uiState.testedLexemes.count,
				gameMode: gameMode,
				timeAvailable: time,
				points: points.points
			)

			if let currentLexem = uiState.currentLexem {
				VStack(alignment: .center, spacing: 8.0) {
					Text(
						currentLexem.word
					)
					.font(.system(size: 26.0, weight: Font.Weight.semibold))
					.padding([.bottom], 128.0)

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
		.navigationBarBackButtonHidden(true)
		.showToolbar(showCloseAlert: $showCloseAlert, gameMode: gameMode) {
			onFinish(points)
		}
		.alert("Are you sure you want to end the game? Your score will not be saved", isPresented: $showCloseAlert) {
			Button("Cancel", role: .cancel) {}
			Button("Close", role: .destructive) {
				dismiss()
			}
		}
	}
}

private struct Header: View {
	let correctAnswers: Int
	let answeredQuetions: Int
	let totalQuetions: Int
	let gameMode: GameMode
	let timeAvailable: Int?
	let points: Int

	private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

	@State
	var correctFontSize: CGFloat = REGULAR_CORRECT_SIZE
	func onCorrectIncrement() {
		withAnimation(.snappy(duration: CORRECT_ANSWER_ANIMATION_DURATION)) {
			correctFontSize = LARGE_CORRECT_SIZE
		}

		DispatchQueue.main.asyncAfter(deadline: .now() + CORRECT_ANSWER_ANIMATION_DURATION + CORRECT_ANSWER_ANIMATION_HOLD_DURATION) {
			withAnimation(.snappy(duration: CORRECT_ANSWER_ANIMATION_DURATION)) {
				correctFontSize = REGULAR_CORRECT_SIZE
			}
		}
	}

	@State
	var elapsedTime: Int = 0
	var progress: Float {
		switch gameMode {
		case .Infinite:
			return 0.0
		case .TimeAttack:
			return Float(elapsedTime) / Float(timeAvailable ?? 1)
		case .Quick:
			return Float(answeredQuetions) / Float(totalQuetions)
		}
	}

	var progressText: String {
		switch gameMode {
		case .Infinite:
			return ""
		case .TimeAttack:
			guard let unwrappedTimeAvaialble = timeAvailable else {
				return ""
			}

			let remainingTime = (unwrappedTimeAvaialble - elapsedTime)
			let minutes = remainingTime / 60
			let seconds = remainingTime % 60

			return String(format: "%02d:%02d", minutes, seconds)
		case .Quick:
			return "\(answeredQuetions)"
		}
	}

	var body: some View {
		HStack {
			VStack(alignment: .center) {
				Text("✅ \(correctAnswers)")
					.font(.system(size: correctFontSize, weight: .medium))
					.foregroundStyle(Color(hex: 0x37d447))
			}
			.frame(width: 72.0, height: 42.0)

			Spacer()
			VStack(spacing: 4.0) {
				Text("Points")
					.font(.system(size: 16.0, weight: .medium))

				Text("\(points)")
					.font(.system(size: 18.0, weight: .medium))
			}
			Spacer()

			if gameMode != .Infinite {
				ZStack(alignment: .center) {
					CircularProgressBar(progress: Double(progress), lineWidth: gameMode == .TimeAttack ? 5.0 : 10.0, size: 48.0)
					Text(progressText)
						.font(.system(size: 14.0, weight: .regular))
						.foregroundStyle(Color.blue)
				}
			}
		}
		.padding([.trailing], gameMode == .Infinite ? 64.0 : 16.0)
		.padding([.top], -42.0)
		.onChange(of: correctAnswers) {
			onCorrectIncrement()
		}
		.onReceive(timer) { _ in
			elapsedTime += 1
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
