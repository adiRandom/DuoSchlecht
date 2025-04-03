//
//  SequenceExtensions.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 30.01.2025.
//

extension Sequence{
	func asyncMap<T: Sendable>(
		_ transform: @escaping (Iterator.Element) async -> T
	) async -> [T] {
		return await withTaskGroup(of: T.self){ taskGroup in
			forEach{element in
				taskGroup.addTask{
					await transform(element)
				}
			}
			
			var results: [T] = []
			for await result in taskGroup{
				results.append(result)
			}
			return results;
		}
	}
}
