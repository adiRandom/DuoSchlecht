//
//  NavPath.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

protocol NavPath: Hashable {}

enum NavPaths {
	struct QuickGame: NavPath {}
	struct TimeAttack: NavPath {}
	struct Infinite: NavPath {}
	struct Home: NavPath {}
	struct EndGame: NavPath {
		let points: Points
	}
}
