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
	let valueFormater: (Int)->String
	let increment: Int
	let navController: NavController
	let title: String
	let destination: any NavPath
    let suggestions: [Int]?
	let onStart: (() -> Void)?

	init(
		isPresented: Binding<Bool>,
		value: Binding<Int>,
		valueFormater: @escaping (Int)->String,
		increment: Int,
		navController: NavController,
		title: String,
		destination: any NavPath,
        suggestions: [Int]? = nil,
		onStart: (() -> Void)? = nil
	) {
		self.isPresented = isPresented
		self.value = value
		self.valueFormater = valueFormater
		self.increment = increment
		self.navController = navController
		self.title = title
		self.destination = destination
		self.onStart = onStart
        self.suggestions = suggestions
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
                
                if let suggestions = config.suggestions {
                    VStack(alignment: .center){
                        Text("Suggested")
                            .padding([.bottom], 4.0)
                            .foregroundStyle(.accent)
                            .font(.system(size:14))
                        HStack{
                            Spacer()
                            ForEach(suggestions, id: \.description){suggestion in
                                Chip(text:  config.valueFormater(suggestion)){
                                    config.value.wrappedValue = suggestion
                                }.padding([.trailing], 4)
                            }
                            Spacer()
                        }
                    }
                    .padding([.leading, .trailing], 16)
                    .padding([.bottom], 18.0)
                }
                
				HStack(alignment: .center, spacing: 12.0) {
					LongPressButton(action: {
						if config.value.wrappedValue >= config.increment {
							config.value.wrappedValue -= config.increment
						}
					}) {
                        Label("", systemImage: "minus.circle")
                            .font(.system(size: 28))
                            .foregroundStyle(.accent)
                            
					}
                    Text(config.valueFormater(config.value.wrappedValue))
						.padding([.top, .bottom], 8.0)
						.padding([.leading, .trailing], 20.0)
						.font(.system(size: 24.0, weight: .medium))
						.foregroundStyle(.accent)
						.background(.textFieldBg)
						.clipShape(.rect(cornerRadius: 10.0))

					LongPressButton(action: {
						config.value.wrappedValue += config.increment
					}) {
                        Label("", systemImage: "plus.circle")
                            .font(.system(size: 28))
                            .foregroundStyle(.accent)	
					}
				}
				.padding([.bottom], 16.0)
				PrimaryButton("Start") {
					config.isPresented.wrappedValue = false
					config.onStart?()
					config.navController.navigateTo(data: config.destination)
				}.disabled(config.value.wrappedValue == 0)
			}
			.presentationDetents([.height(300.0)])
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
            valueFormater: {value in "\(value)"},
			increment: WORDS_INCREMENT,
			navController: navController,
			title: "How many words\n do you want to practice?",
			destination: NavPaths.QuickGame(
				wordCount: words.wrappedValue, knownWordsOnly: knownWordsOnly
			),
            suggestions: [10, 15, 25, 35],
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
        let valueForamter: (Int)->String = { value in
            let seconds = value % 60
            let minutes = value / 60
            return "\(minutes):\(seconds)"
        }
	

		let config = PresentBottomSheetConfig(
			isPresented: isPresented, value: time,
			valueFormater: valueForamter,
			increment: WORDS_INCREMENT,
			navController: navController,
			title: "For how long\n do you want to practice?",
			destination: NavPaths.TimeAttack(
				time: time.wrappedValue, knownWordsOnly: knownWordsOnly
			),
            suggestions: [45, 60, 120, 210],
			onStart: { UserDefaultsWrapper.lastTime = time.wrappedValue }
		)

		return presentBottomSheet(for: config)
	}
}
