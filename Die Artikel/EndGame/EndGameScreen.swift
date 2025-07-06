//
//  EndGameScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 15.02.2025.
//

import DotLottie
import SwiftData
import SwiftUI

struct EndGameScreen: View {
	private let points: Points
	@Environment(\.modelContext) private var modelContext: ModelContext
	@State private var isHighScore: Bool = false
	@Environment(NavController.self) var navControler: NavController
	@State private var presentLottie: Bool = false

	init(points: Points) {
		self.points = points
	}

	private func loadQuery() {
		isHighScore = points.isHighScore(modelContext: modelContext)
	}

	private var title: String {
		return isHighScore ? "Congratulations!" : "Game Over!"
	}

	private var subtitle: String {
		return isHighScore ? "New High Score!" : "You did well!"
	}

	var body: some View {
		ZStack {
            GlowingBackground(baseColor: .backgroundAccent, pulseColor: .accent)
			VStack(alignment: .center) {
				Spacer()
				Text(title)
					.font(.system(size: 30.0, weight: .bold))
					.padding([.bottom], 8.0)
				Text(subtitle)
					.font(.system(size: 20.0, weight: .medium))
					.padding([.bottom], 32.0)
				AnimatedCounterView(targetNumber: points.points, duration: 2)
				Text("POINTS")
					.font(.system(size: 18.0, weight: .regular))
					.padding([.bottom], 20.0)
				Text("Keep practicing!").padding(.bottom)

				if presentLottie {
					DotLottieAnimation(fileName: "thumbsup", config: AnimationConfig(
						autoplay: true,
						speed: 0.5
					)).view()
						.frame(width: 128, height: 128)
						.transition(.opacity.combined(with: .scale))
				}

				Spacer()

				if presentLottie {
					PrimaryButton("Continue") {
						navControler.navigateTo(data: NavPaths.Home())
					}
					.transition(.opacity.combined(with: .scale))
					.zIndex(2)
				}
			}

			if presentLottie && isHighScore {
				DotLottieAnimation(
					fileName: "confetti",
					config: AnimationConfig(
						autoplay: true,
						speed: 0.5
					)
				).view()
					.frame(maxWidth: .infinity, maxHeight: .infinity) // Limit frame size
					.allowsHitTesting(false) // Ensure it does not block interactions
					.transition(.opacity)
					.zIndex(1)
			}
		}
		.navigationBarBackButtonHidden()
		.onAppear {
			loadQuery()
			points.saveIfHighScore(modelContext: modelContext)
			DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
				withAnimation(.easeInOut) {
					presentLottie = true
				}
			}
		}
	}
}

#Preview {
	EndGameScreen(points: Points(points: 10000, gameMode: GameMode.Quick))
		.modelContainer(previewDatabsaeContainer)
		.environment(NavController())
}
