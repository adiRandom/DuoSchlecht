//
//  GameScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import datalib
import SwiftData
import SwiftUI

struct GameLexemesContext<Content: View>: View {
	private let count: Int
	@Query private var lexemes: [Lexem]
	@ViewBuilder private let viewBuilder: (GameUiState)->Content

	@State
	var gameLexemes: GameUiState = GameUiState()
	
	init(count: Int, content: @escaping (GameUiState)->Content) {
		self.count = count 
		self.viewBuilder = content
	}

	var body: some View {
		return viewBuilder(gameLexemes)
			.modelContainer(DatabaseManager.shared.container)
			.onChange(of: lexemes, initial: true) {
				gameLexemes = getGameUiState()
			}
	}
	
	private func getGameUiState()-> GameUiState{
		let randomLexems = lexemes.isEmpty ? [] : (0 ..< count).map { _ in lexemes.randomElement()! }
		return GameUiState(testedLexemes: randomLexems)
	}
}

struct GameScreen: View {
	var body: some View {
		return GameLexemesContext(count: 10) { uiState in
			VStack(alignment: .leading) {
				Header(correctAnswers: uiState.correctAnswers, answeredQuetions: uiState.currentLexemIndex, totalQuetions: uiState.testedLexemes.count)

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
							uiState.testAnswer(gender: .Male)
						}
						GenderButton(
							gender: .Female,
							wrongAnswer: uiState.isRightAnswer[.Female]!.not(),
							highlight: uiState.highlightCorrectAnswer && uiState.isRightAnswer[.Female]!,
							revertAfterPressDelay: ANSWER_DELAY
						) {
							uiState.testAnswer(gender: .Female)
						}
						GenderButton(
							gender: .Neuter,
							wrongAnswer: uiState.isRightAnswer[.Neuter]!.not(),
							highlight: uiState.highlightCorrectAnswer && uiState.isRightAnswer[.Neuter]!,
							revertAfterPressDelay: ANSWER_DELAY
						) {
							uiState.testAnswer(gender: .Neuter)
						}
					}
					.frame(maxWidth: .infinity, maxHeight: .infinity)
					.padding([.leading, .trailing], 16.0)
				}
			}
			.padding([.top], -48.0)
			.modelContainer(DatabaseManager.shared.container)
			.toolbar {
				ToolbarItem(placement: .principal) {
					Text("🇩🇪 Quick Game").font(.system(size: 20.0, weight: Font.Weight.medium)).frame(maxWidth: .infinity, alignment: .center)
				}
			}
		}
	}
}

struct Header: View {
	let correctAnswers: Int
	let answeredQuetions: Int
	let totalQuetions: Int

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
				Text("1000")
					.font(.system(size: 18.0, weight: .medium))
			}
			Spacer()
			ZStack(alignment: .center) {
				CircularProgressBar(progress: Double(answeredQuetions) / Double(totalQuetions), size: 36.0)
				Text("\(answeredQuetions)")
					.font(.system(size: 14.0, weight: .regular))
					.foregroundStyle(Color.blue)
			}
		}.padding([.trailing], 16.0)
			.onChange(of: correctAnswers) {
				onCorrectIncrement()
			}
	}
}

#Preview {
	GameScreen()
		.modelContainer(previewDatabsaeContainer)
}
