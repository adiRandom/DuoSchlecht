//
//  NavPath.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

protocol NavPath: Hashable {}

enum NavPaths {
	struct QuickGame: NavPath {
		let wordCount: Int
	}
	struct TimeAttack: NavPath {
		let time: Int
	}
	struct Infinite: NavPath {}
	struct Home: NavPath {}
	struct EndGame: NavPath {
		let points: Points
	}
}
