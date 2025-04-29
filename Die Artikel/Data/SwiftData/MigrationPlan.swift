//
//  MigrationPlan.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 29.04.2025.
//
import SwiftData
import Foundation

typealias LatestLexem = Lexem

struct MigrationPlan: SchemaMigrationPlan {
	static var schemas: [any VersionedSchema.Type] = [Schema1.self, Schema2.self]

	struct Schema1: VersionedSchema {
		@Model
		public class Lexem: Equatable, Identifiable {
			public var word: String

			@Attribute(.transformable(by: TranslationValueTransformer.self))
			public var translations: [String]

			@Attribute(.transformable(by: GenderValueTransformer.self))
			public var gender: Gender?

			@Attribute
			public var imageUrl: String? = nil

			public init(word: String, translations: [String], gender: Gender?, imageUrl: String? = nil) {
				self.word = word
				self.translations = translations
				self.gender = gender
				self.imageUrl = imageUrl
			}
			
			func migrate() -> LatestLexem{
				return .init(word: word, translations: translations, gender: gender, imageUrl: imageUrl)
			}
		}

		static var versionIdentifier = Schema.Version(1, 0, 0)

		static var models: [any PersistentModel.Type] {
			[Lexem.self, Points.self]
		}
	}

	struct Schema2: VersionedSchema {
		static var versionIdentifier = Schema.Version(1, 1, 0)

		static var models: [any PersistentModel.Type] {
			[Lexem.self, Points.self]
		}
		
		static func migrationStage() -> MigrationStage{
			return .custom(fromVersion: Schema1.self, toVersion: Schema2.self, willMigrate: {modelContext in
				let lexemes = try! modelContext.fetch(FetchDescriptor<Schema1.Lexem>())
				let updatedLexemes = lexemes.map{lexem in lexem.migrate()}
				
				modelContext.insertAll(updatedLexemes)
				try? modelContext.save()
			}, didMigrate: nil)
		}
	}

	static var stages: [MigrationStage] {
		[
			Schema2.migrationStage()
		]
	}
}
