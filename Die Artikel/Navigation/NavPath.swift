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
		let knownWordsOnly: Bool
	}

	struct TimeAttack: NavPath {
		let time: Int
		let knownWordsOnly: Bool
	}

	struct Infinite: NavPath {
		let knownWordsOnly: Bool
	}

	struct Home: NavPath {}
	struct EndGame: NavPath {
		let points: Points
	}
    
    struct KnownWords: NavPath{}
}
