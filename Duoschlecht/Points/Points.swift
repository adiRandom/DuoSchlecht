//
//  Points.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.02.2025.
//
import SwiftData
import Foundation

@Model
public final class Points: Equatable {
	var points: Int = 0
	
	@Attribute(.unique)
	var gameMode: GameMode
	
	@Attribute(.ephemeral)
	private var timer: Int64
	
	init(points: Int = 0, gameMode: GameMode = .Quick) {
		self.points = points
		self.gameMode = gameMode
		self.timer = Date.nowMs()
	}

	
	func startTimer() {
		timer = Date.nowMs()
	}
	
	func awardPoints(isCorrectAnswer: Bool) {
		if isCorrectAnswer.not() {
			return
		}
		
		let elapsedTime = Date.nowMs() - timer
		points += getPoints(elapsedTime: elapsedTime)
	}
	
	private func getPoints(elapsedTime: Int64) -> Int {
		if elapsedTime < 500 {
			return 1000
		} else if elapsedTime < 1000 {
			return 800
		} else if elapsedTime < 2000 {
			return 500
		} else if elapsedTime < 5000 {
			return 300
		} else if elapsedTime < 1000 {
			return 200
		} else {
			return 100
		}
	}
}

