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

@Model
public class Lexem: Equatable {
	public var word: String

	public var translations: String

	@Attribute(.transformable(by: GenderValueTransformer.self))
	public var gender: Gender?

	@Attribute
	public var imageUrl: String?
	
	public var slug: String{
		Lexem.getSlug(word: word, translation: translations)
	}

	public init(word: String, translations: String, gender: Gender?) {
		self.word = word
		self.translations = translations
		self.gender = gender
	}

	public static func getSlug(word: String, translation: String) -> String{
		return "\(word.lowercased())-\(translation.lowercased())"
	}
}
