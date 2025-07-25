//
//  GameMode.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

enum GameMode: String, Codable {
	case Quick
	case TimeAttack
    case Infinite
}


extension GameMode {
    static func list() -> [GameMode] {
        [.Quick, .TimeAttack, .Infinite]
    }
}

let TIME_ATTACK_TIME_DEFAULT = 60 // 60s
