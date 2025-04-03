//
//  Noun.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.03.2025.
//

struct Noun: Decodable {
	let german: String
	let english: String
	let gender: Gender

	enum CodingKeys: String, CodingKey {
		case german
		case english
		case gender
	}

	init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		german = try container.decode(String.self, forKey: .german)
		english = try container.decode(String.self, forKey: .english)
		
		let genderString = try container.decode(String.self, forKey: .gender)
		switch genderString {
		case "m":
			gender = .Male
		case "f":
			gender = .Female
		default:
			gender = .Neuter
		}
	}
}
