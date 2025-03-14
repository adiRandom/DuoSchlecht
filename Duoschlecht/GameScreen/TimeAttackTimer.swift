//
//  TimeAttackTimer.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 22.02.2025.
//

import Combine
import SwiftUI

@Observable
class TimeAttackTimer {
	let initialTime: Int
	var elapsedTime: Int = 0
	var remainingTime: Int
	var timer: AnyCancellable?
	let timeElapsed = PassthroughSubject<Void, Never>()
	
	var progress: Float {
		return Float(self.elapsedTime) / Float(self.initialTime)
	}
	
	init(time: Int) {
		self.initialTime = time
		self.remainingTime = time
	}
	
	func connect() {
		self.timer = Timer.publish(every: 1, on: .main, in: .common)
			.autoconnect()
			.receive(on: DispatchQueue.main)
			.sink { [weak self] _ in
				self?.elapsedTime += 1
				self?.remainingTime -= 1
			
				if let remainingTime = self?.remainingTime, remainingTime < 0 {
					self?.timeElapsed.send(())
					self?.timer?.cancel()
				}
			}
	}
	
	func disconnect() {
		self.timer?.cancel()
	}
}
