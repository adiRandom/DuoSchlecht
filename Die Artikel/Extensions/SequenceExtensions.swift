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
	
	func asyncForEach(
		_ perform: @escaping (Iterator.Element) async -> Void
	) async{
		await withTaskGroup(of: Void.self){ taskGroup in
			forEach{element in
				taskGroup.addTask{
					await perform(element)
				}
			}
		}
	}
	
	func asyncFlatMap<T>(
		_ transform: @escaping (Iterator.Element) async -> [T]
	) async -> [T] {
		return await withTaskGroup(of: [T].self){ taskGroup in
			forEach{element in
				taskGroup.addTask{
					await transform(element)
				}
			}
			
			var results: [T] = []
			for await result in taskGroup{
				results.append(contentsOf: result)
			}
			return results;
		}
	}}
