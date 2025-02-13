//
//  Points.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.02.2025.
//
import SwiftUI

@Observable
public class Points: Equatable {
	var points: Int = 0
	public static func == (lhs: Points, rhs: Points) -> Bool {
		return lhs.points == rhs.points
	}
	
	private var timer = Date.nowMs()
	
	func startTimer() {
		timer = Date.nowMs()
	}
	
	func awardPoints(isCorrectAnswer: Bool) {
		if isCorrectAnswer.not(){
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
