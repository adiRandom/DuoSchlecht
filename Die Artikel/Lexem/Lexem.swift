//
//  Lexem.swift
//
//
//  Created by Adrian Pascu on 29.01.2025.
//
import Foundation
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
public final class Lexem: Equatable, Identifiable, Alphabetizable {
	public var name: String {
		return word
	}

	public var id: UUID = UUID()

	public var word: String

	@Attribute(.transformable(by: TranslationValueTransformer.self))
	public var translations: [String]

	@Attribute(.transformable(by: GenderValueTransformer.self))
	public var gender: Gender?

	public var image: UnsplashImage? = nil

	public var addDate: Date? = Date.now

	public required init(
		id: UUID = UUID(),
		word: String,
		translations: [String],
		gender: Gender?,
		image: UnsplashImage? = nil,
		addDate: Date = Date.now
	) {
		self.id = id
		self.word = word
		self.translations = translations
		self.gender = gender
		self.image = image
		self.addDate = addDate
	}

	func getImage() async -> UnsplashImage? {
        let modelContext = DatabaseManager.getModelContext()
		if image == nil {
			image = await UnsplashService.shared?.getImage(lexem: self)
			try? await update(modelContext: modelContext)
		}

		print("\(word) - \(image?.url)")

		return image
	}
}

extension Lexem: CKEntity {}
