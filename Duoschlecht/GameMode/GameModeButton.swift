//
//  GameModeButton.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftData
import SwiftUI

let GAME_MODE_IMAGES: [GameMode: ImageResource] = [
	.Quick: .translate,
	.Infinite: .infinite,
	.TimeAttack: .timer
]

let GAME_MODE_TITLE: [GameMode: String] = [
	.Quick: "Quick Game",
	.Infinite: "Infinite",
	.TimeAttack: "Time Attack"
]

let GAME_MODE_GRADIENT: [GameMode: LinearGradient] = [
	.Quick: LinearGradient(
		gradient: Gradient(
			colors: [
				Color(hex: 0xFFC20A),
				Color(hex: 0x721616)
			]
		),
		startPoint: .topLeading,
		endPoint: .bottomTrailing
	),
	.TimeAttack: LinearGradient(
		gradient: Gradient(
			colors: [
				Color(hex: 0xA5FFFF),
				Color(hex: 0xF0C839)
			]
		),
		startPoint: .topLeading,
		endPoint: .bottomTrailing
	),
	.Infinite: LinearGradient(
		gradient: Gradient(
			colors: [
				Color(hex: 0x4BEE5B),
				Color(hex: 0x4A61AC)
			]
		),
		startPoint: .topLeading,
		endPoint: .bottomTrailing
	)
]

let GAME_MODE_COLOR: [GameMode: Color] = [
	.Quick: Color(hex: 0xFFB933),
	.TimeAttack: Color(hex: 0xACF3FF),
	.Infinite: Color(hex: 0x83EC7A)
]

public struct GameModeButton: View {
	let gameMode: GameMode
	let onClick: ()->Void

	@Query() private var highScores: [Points]
	private var highScore: String {
		guard let score = highScores.first else { return "-" }
		return String(describing: score.points)
	}

	init(gameMode: GameMode, onClick: @escaping ()->Void) {
		self.gameMode = gameMode
		self.onClick = onClick

		_highScores = Query(Points.highScoreQuery(gameMode: gameMode))
	}

	public var body: some View {
		VStack(spacing: 0) {
			VStack {
				Image(GAME_MODE_IMAGES[gameMode]!)
					.resizable()
					.frame(width: 64, height: 64)
			}
			.frame(width: 120, height: 106)
			.background(GAME_MODE_GRADIENT[gameMode])
			
			VStack(alignment: .leading, spacing: 0) {
				Text(GAME_MODE_TITLE[gameMode]!)
					.font(.system(size: 14, weight: .medium))
					.foregroundStyle(.black)
					.padding(.bottom, 4)
					.frame(maxWidth: .infinity, alignment: .leading)
				
				Text("Highscore: \(highScore)")
					.font(.system(size: 11, weight: .regular))
					.foregroundStyle(.black)
					.frame(maxWidth: .infinity, alignment: .leading)
			}
			.padding(.vertical, 4)
			.padding(.horizontal, 8)
			.frame(width: 120, height: 54)
			.background(GAME_MODE_COLOR[gameMode]!)
		}
		.clipShape(.rect(cornerRadius: 10.0))
		.onTapGesture(perform: onClick)
	}
}

#Preview {
	GameModeButton(gameMode: .Quick) {}
}
