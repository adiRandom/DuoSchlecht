//
//  SubjectExtension.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 04.05.2025.
//
import Combine

extension Subject{
	func sinkFirst() async -> Output {
		 await withCheckedContinuation { continuation in
			 var cancellable: AnyCancellable?
			 
			 cancellable = self.sink(receiveCompletion: { _ in
				 cancellable?.cancel()
			 }, receiveValue: { value in
				 continuation.resume(returning: value)
				 cancellable?.cancel()
			 })
		 }
	 }
}
