//
//  Points.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.02.2025.
//
import Foundation
import SwiftData

@Model
public final class Points: Equatable {
	var points: Int = 0
	
	@Attribute(.ephemeral)
	var correctAnswers: Int = 0
	
	@Attribute(.unique)
	var rawGameMode: String
	
	var gameMode: GameMode {
		get {
			return GameMode(rawValue: rawGameMode) ?? .Quick
		}
		set {
			rawGameMode = newValue.rawValue
		}
	}
	
	@Attribute(.ephemeral)
	private var timer: Int64 = Date.nowMs()
	
	convenience init(points: Int = 0, gameMode: GameMode?) {
		self.init(points: points, rawGameMode: gameMode?.rawValue ?? "Quick")
	}
	
	init(points: Int = 0, rawGameMode: String = "Quick") {
		self.points = points
		self.rawGameMode = rawGameMode
	}

	func startTimer() {
		timer = Date.nowMs()
	}
	
	func awardPoints() {
		let elapsedTime = Date.nowMs() - timer
		points += getPoints(elapsedTime: elapsedTime)
		correctAnswers += 1
	}
	
	private func getPoints(elapsedTime: Int64) -> Int {
		if elapsedTime < 2000 {
			return 1000
		} else if elapsedTime < 4000 {
			return 800
		} else if elapsedTime < 8000 {
			return 500
		} else if elapsedTime < 15000 {
			return 300
		} else if elapsedTime < 20000 {
			return 200
		} else {
			return 100
		}
	}
}


extension Points: CKEntity{
	
}
