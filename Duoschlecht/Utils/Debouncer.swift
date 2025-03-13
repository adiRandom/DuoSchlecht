//
//  Debouncer.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.03.2025.
//

import Foundation

class Debouncer {
	private let delay: TimeInterval
	private var workItem: DispatchWorkItem?
	private let queue: DispatchQueue

	init(delay: TimeInterval, queue: DispatchQueue = .main) {
		self.delay = delay
		self.queue = queue
	}

	func debounce(action: @escaping @Sendable () async -> Void) {
			workItem?.cancel()
			
			let newWorkItem = DispatchWorkItem {
				Task {
					await action()
				}
			}
			
			workItem = newWorkItem
			
			queue.asyncAfter(deadline: .now() + delay, execute: newWorkItem)
		}
}
