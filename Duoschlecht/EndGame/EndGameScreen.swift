//
//  EndGameScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 15.02.2025.
//

import datalib
import SwiftData
import SwiftUI

struct EndGameScreen: View {
	private let points: Points
	@Environment(\.modelContext) private var modelContext: ModelContext
	@State private var isHighScore: Bool = false
	@Environment(NavController.self) var navControler: NavController
	
	init(points: Points) {
		self.points = points
	}
	
	private func loadQuery(){
		isHighScore = points.isHighScore(modelContext: modelContext)
	}
	
	private var title: String {
		return isHighScore ? "Congratulations!" : "Game Over!"
	}
	
	private var subtitle: String {
		return isHighScore ? "New High Score!" : "You did well!"
	}
	
	var body: some View {
		VStack(alignment: .center) {
			Spacer()
			Text(title)
				.font(.system(size: 30.0, weight: .bold))
				.padding([.bottom], 8.0)
			Text(subtitle)
				.font(.system(size: 20.0, weight: .medium))
				.padding([.bottom], 64.0)
			Text("\(points.points)")
				.font(.system(size: 32.0, weight: .medium))
				.padding([.bottom], 2.0)
			Text("POINTS")
				.font(.system(size: 20.0, weight: .regular))
				.padding([.bottom], 20.0)
			Text("Keep practicing!")
			Spacer()
			Button(action: {
				navControler.navigateTo(data: NavPaths.Home())
			}) {
				Text("Continue")
					.foregroundStyle(Color.white)
					.padding()
					.frame(width: 200, height: 50)
					.background(Color.blue)
					.cornerRadius(10.0)
			}
		}
		.navigationBarBackButtonHidden()
		.onAppear(){
			loadQuery()
			points.saveIfHighScore(modelContext: modelContext)
		}
	}
}


#Preview {
	EndGameScreen(points: Points(points: 10000, gameMode: GameMode.Quick))
		.modelContainer(previewDatabsaeContainer)
		.environment(NavController())
}
