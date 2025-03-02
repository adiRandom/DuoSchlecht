//
//  ModelContextExtensions.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 16.02.2025.
//

import SwiftData

public extension ModelContext {
	func insertAll(_ models: [some PersistentModel]) {
		models.forEach { model in
			insert(model)
		}
	}
}
