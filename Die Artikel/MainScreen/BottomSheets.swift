//
//  BottomSheets.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 17.02.2025.
//
import SwiftUI

private let WORDS_INCREMENT = 5
private let TIME_INCREMENT: Int = 30 // s

private struct PresentBottomSheetConfig {
	let isPresented: Binding<Bool>
	let value: Binding<Int>
	let valueFormated: String
	let increment: Int
	let navController: NavController
	let title: String
	let destination: any NavPath
	let onStart: (() -> Void)?

	init(
		isPresented: Binding<Bool>,
		value: Binding<Int>,
		valueFormated: String,
		increment: Int,
		navController: NavController,
		title: String,
		destination: any NavPath,
		onStart: (() -> Void)? = nil
	) {
		self.isPresented = isPresented
		self.value = value
		self.valueFormated = valueFormated
		self.increment = increment
		self.navController = navController
		self.title = title
		self.destination = destination
		self.onStart = onStart
	}
}

extension View {
	private func presentBottomSheet(for config: PresentBottomSheetConfig) -> some View {
		return sheet(isPresented: config.isPresented) {
			VStack {
				Text(config.title)
					.padding([.bottom], 12.0)
					.padding([.top], 32.0)
					.multilineTextAlignment(.center)
					.fixedSize(horizontal: false, vertical: true)
					.font(.system(size: 18.0, weight: .semibold))
				HStack(alignment: .center, spacing: 12.0) {
					LongPressButton(action: {
						if config.value.wrappedValue >= config.increment {
							config.value.wrappedValue -= config.increment
						}
					}) {
						Image(systemName: "minus.circle")
							.resizable()
							.frame(width: 28.0, height: 28.0)
					}
					Text("\(config.valueFormated)")
						.padding([.top, .bottom], 8.0)
						.padding([.leading, .trailing], 20.0)
						.font(.system(size: 24.0, weight: .medium))
						.foregroundStyle(.accent)
						.background(.textFieldBg)
						.clipShape(.rect(cornerRadius: 10.0))

					LongPressButton(action: {
						config.value.wrappedValue += config.increment
					}) {
						Image(systemName: "plus.circle")
							.resizable()
							.frame(width: 28.0, height: 28.0)
					}
				}
				.padding([.bottom], 12.0)
				PrimaryButton("Start") {
					config.isPresented.wrappedValue = false
					config.onStart?()
					config.navController.navigateTo(data: config.destination)
				}.disabled(config.value.wrappedValue == 0)
			}
			.presentationDetents([.height(250.0)])
			.presentationCornerRadius(10.0)
			.presentationDragIndicator(.visible)
		}
	}

	func selectorSheetForQuickGame(
		isPresented: Binding<Bool>,
		words: Binding<Int>,
		navController: NavController,
		knownWordsOnly: Bool
	) -> some View {
		let config = PresentBottomSheetConfig(
			isPresented: isPresented,
			value: words,
			valueFormated: "\(words.wrappedValue)",
			increment: WORDS_INCREMENT,
			navController: navController,
			title: "How many words\n do you want to practice?",
			destination: NavPaths.QuickGame(
				wordCount: words.wrappedValue, knownWordsOnly: knownWordsOnly
			),
			onStart: { UserDefaultsWrapper.words = words.wrappedValue }
		)

		return presentBottomSheet(for: config)
	}

	func selectorSheetForTimeAttack(
		isPresented: Binding<Bool>,
		time: Binding<Int>,
		navController: NavController,
		knownWordsOnly: Bool
	) -> some View {
		let seconds = time.wrappedValue % 60
		let minutes = time.wrappedValue / 60

		let config = PresentBottomSheetConfig(
			isPresented: isPresented, value: time,
			valueFormated: "\(minutes):\(seconds)",
			increment: WORDS_INCREMENT,
			navController: navController,
			title: "For how long\n do you want to practice?",
			destination: NavPaths.TimeAttack(
				time: time.wrappedValue, knownWordsOnly: knownWordsOnly
			),
			onStart: { UserDefaultsWrapper.lastTime = time.wrappedValue }
		)

		return presentBottomSheet(for: config)
	}
}
