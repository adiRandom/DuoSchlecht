//
//  Query.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 15.02.2025.
//

import datalib
import SwiftData
import SwiftUI

extension Points {
	private static func highScoreQuery(gameMode: GameMode) -> FetchDescriptor<Points> {
		var descriptor = FetchDescriptor<Points>(predicate: #Predicate { points in
			points.gameMode == gameMode
		}, sortBy: [SortDescriptor(\.points, order: .reverse)])
		descriptor.fetchLimit = 1

		return descriptor
	}

	func isHighScore(modelContext: ModelContext) -> Bool {
		do {
			let highScore = try modelContext.fetch(Points.highScoreQuery(gameMode: self.gameMode)).first
			return (highScore?.points ?? 0) <= self.points
		} catch {
			return true
		}
	}	

	func saveHighScore(modelContext: ModelContext) {
		do {
			let gameMode = self.gameMode
			try modelContext.delete(model: Points.self, where: #Predicate { points in
				points.gameMode == gameMode
			})
			modelContext.insert(self)
			try modelContext.save()
		} catch {
			// No need to do anything
		}
	}
}
