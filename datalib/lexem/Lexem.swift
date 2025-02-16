//
//  Lexem.swift
//
//
//  Created by Adrian Pascu on 29.01.2025.
//
import SwiftData

public enum Gender: String, Codable {
	case Male
	case Female
	case Neuter

	public var article: String {
		return switch self {
		case .Male: "Der"
		case .Female: "Die"
		case .Neuter: "Das"
		}
	}
}

public struct LexemDto: Codable {
	let text: String
	let translations: [String]

	public init(text: String, translations: [String]) {
		self.text = text
		self.translations = translations
	}
}

@Model
public class Lexem: Equatable, Codable {
	@Attribute(.unique)
	public var word: String

	@Attribute(.transformable(by: TranslationValueTransformer.self))
	public var translations: [String]

	@Attribute(.transformable(by: GenderValueTransformer.self))
	public var gender: Gender?

	@Attribute
	public var imageUrl: String?

	public init(word: String, translations: [String], gender: Gender?) {
		self.word = word
		self.translations = translations
		self.gender = gender
	}

	public required init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		
		word = try container.decode(String.self, forKey: .word)
		translations = try container.decode([String].self, forKey: .translations)
		gender = try container.decodeIfPresent(Gender.self, forKey: .gender)
		imageUrl = try container.decodeIfPresent(String.self, forKey: .imageUrl)
	}

	public func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(word, forKey: .word)
		try container.encode(translations, forKey: .translations)
		try container.encodeIfPresent(gender, forKey: .gender)
		try container.encodeIfPresent(imageUrl, forKey: .imageUrl)
	}

	enum CodingKeys: CodingKey {
		case word
		case translations
		case gender
		case imageUrl
	}
}
