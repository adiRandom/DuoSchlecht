//
//  Lexem.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 27.01.2025.
//

public struct LexemDto: Decodable {
	public let text: String
	public let translations: [String]
	
	public init(text: String, translations: [String]) {
		self.text = text
		self.translations = translations
	}
	
	public init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		text = try container.decode(String.self, forKey: .text)
		translations = try container.decode([String].self, forKey: .translations)
	}
	
	enum CodingKeys: String, CodingKey {
		case text
		case translations
	}
}

struct PaginationDatga: Decodable {
	let nextStartIndex: Int?
}

struct LexemPage: Decodable {
	let learnedLexemes: [LexemDto]
	let pagination: PaginationDatga
}

struct ProgressedSkill: Encodable {
	let finishedLevels: Int
	let finishedSessions: Int
	let skillId: IdWrapper

	init(finishedLevels: Int, finishedSessions: Int, skillId: String) {
		self.finishedLevels = finishedLevels
		self.finishedSessions = finishedSessions
		self.skillId = IdWrapper(id: skillId)
	}

	struct IdWrapper: Encodable {
		let id: String
	}
}

struct LexemRequest: Encodable {
	let lastTotalLexemeCount: Int = 0
	let progressedSkills: [ProgressedSkill]
}
