//
//  Query.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 15.02.2025.
//

import SwiftData
import SwiftUI
import os

extension Points {
	static func getAllHighScores(modelContext: ModelContext) -> [Points]{
		var descriptor = FetchDescriptor<Points>()
		
		return (try? modelContext.fetch(descriptor)) ?? []
	}
	
	static func highScoreQuery(gameMode: GameMode) -> FetchDescriptor<Points> {
		var descriptor = FetchDescriptor<Points>(predicate: #Predicate { points in
			points.rawGameMode == gameMode.rawValue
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

	func saveIfHighScore(modelContext: ModelContext) {
		do {
			let highScore = try modelContext.fetch(Points.highScoreQuery(gameMode: self.gameMode)).first
			let isNewHighScore = (highScore?.points ?? 0) <= self.points
			let gameMode = self.gameMode

			if isNewHighScore.not() {
				return
			}

			if highScore != nil {
				try modelContext.delete(model: Points.self, where: #Predicate { points in
					points.rawGameMode == gameMode.rawValue
				})
			}

			modelContext.insert(self)
			try modelContext.save()
		} catch {
			Logger().error("\(error.localizedDescription)")
		}
	}
}
