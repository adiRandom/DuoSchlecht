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

public struct LexemDto {
	let text: String
	let translations: [String]

	public init(text: String, translations: [String]) {
		self.text = text
		self.translations = translations
	}
}

@Model
public final class Lexem: Equatable {
	@Attribute(.unique)
	public var word: String

	@Attribute(.transformable(by: TranslationValueTransformer.self))
	public var translations: [String]

	@Attribute(.transformable(by: GenderValueTransformer.self))
	public var gender: Gender?

	@Attribute
	public var imageUrl: String?

	init(word: String, translations: [String], gender: Gender?) {
		self.word = word
		self.translations = translations
		self.gender = gender
	}
}
