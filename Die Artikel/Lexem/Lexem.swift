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
    
    public var draftCount: Int = 0
    
    public var mistakeRating: Double = 1.0

	public required init(
		id: UUID = UUID(),
		word: String,
		translations: [String],
		gender: Gender?,
		image: UnsplashImage? = nil,
		addDate: Date = Date.now,
        draftCount: Int = 0,
        mistakeRating: Double = 1.0
	) {
		self.id = id
		self.word = word
		self.translations = translations
		self.gender = gender
		self.image = image
		self.addDate = addDate
        self.draftCount = draftCount
        self.mistakeRating = mistakeRating
	}

	func getImage() async -> UnsplashImage? {
        let modelContext = DatabaseManager.getModelContext()
		if image == nil {
			image = await UnsplashService.shared?.getImage(lexem: self)
			try? await update(modelContext: modelContext)
		}

		return image
	}
    
    func incrementMistakeRating() {
        let current = self.mistakeRating
        let root = sqrt(current)
        let increased = pow(root + 1, 2)
        let rounded = floor(increased * 100) / 100
        
        self.mistakeRating = rounded
    }
    
    func decrementMistakeRating() {
        let current = self.mistakeRating
        let decreased = current / 2
        let rounded = floor(decreased * 100) / 100
        
        self.mistakeRating = rounded
    }
}

extension Lexem: CKEntity {}
