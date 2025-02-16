//
//  GameModeButton.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftData
import SwiftUI

let GAME_MODE_IMAGES: [GameMode: ImageResource] = [
	.Quick: .gameModePlaceHolder,
	.Infinite: .gameModePlaceHolder,
	.TimeAttack: .gameModePlaceHolder
]

let GAME_MODE_DESCRIPTIONS: [GameMode: String] = [
	.Quick: "Quick Game Description Placeholder",
	.Infinite: "Infinite Game Description Placeholder",
	.TimeAttack: "Time Attack Description Placeholder"
]

public struct GameModeButton: View {
	let gameMode: GameMode
	let onClick: ()->Void

	@Query() private var highScores: [Points]
	// TODO: This doesn't load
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
		HStack(alignment: .center) {
			Text("\(highScores.count)")
			Image(GAME_MODE_IMAGES[gameMode]!)
				.resizable()
				.frame(width: 128.0, height: 128.0)
				.padding([.trailing], 32)
			Spacer()
			VStack(alignment: .leading) {
				Text(gameMode.rawValue.capitalized).font(.system(size: 18, weight: .bold))
				Text(GAME_MODE_DESCRIPTIONS[gameMode]!).font(.system(size: 14)).foregroundStyle(Color.gray)
				Text("Highscore: \(highScore)").foregroundStyle(Color.yellow).padding([.top], 32)
			}
		}
		.frame(maxWidth: .infinity)
		.onTapGesture(perform: onClick)
		.padding([.top, .bottom], 16.0)
		.padding([.leading, .trailing], 18.0)
		.border(.primary, width: 2.0)
		.cornerRadius(4.0)
		.contentShape(Rectangle())
	}
}

#Preview {
	GameModeButton(gameMode: .Quick) {}
}
