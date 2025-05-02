//
//  Lexem.swift
//
//
//  Created by Adrian Pascu on 29.01.2025.
//
import AlphabetScrollBar
import SwiftData
import Foundation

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
final public class Lexem: Equatable, Identifiable {
	public var id: UUID = UUID()
	
	public var word: String

	@Attribute(.transformable(by: TranslationValueTransformer.self))
	public var translations: [String]

	@Attribute(.transformable(by: GenderValueTransformer.self))
	public var gender: Gender?

	@Attribute
	public var imageUrl: String?

	required public init(id: UUID = UUID(), word: String, translations: [String], gender: Gender?, imageUrl: String? = nil) {
		self.id = id
		self.word = word
		self.translations = translations
		self.gender = gender
		self.imageUrl = imageUrl
	}
}

extension Lexem: CKEntity{
	
}
