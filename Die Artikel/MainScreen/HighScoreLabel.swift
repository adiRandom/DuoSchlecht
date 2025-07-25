//
//  HighScore.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 24.07.2025.
//

import SwiftData
import SwiftUI

struct HighScoreLabel: View {
    @Query private var points: [Points]
    private var highScore: String {
        guard let score = points.first else { return "-" }
        return String(describing: score.points)
    }
    
    init(gameMode: GameMode){
        _points = Query(Points.highScoreQuery(gameMode: gameMode))
    }

    var body: some View {
        Text("High Score: \(highScore)")
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(.white)
    }
}
