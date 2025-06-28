//
//  MigrationPlan.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 29.04.2025.
//
import Foundation
import SwiftData

typealias LatestLexem = Lexem

struct MigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] = [Schema1.self, Schema2.self, Schema3.self, Schema4.self, Schema5.self]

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

			func migrate() -> Schema2.Lexem {
				return .init(word: word, translations: translations, gender: gender, imageUrl: imageUrl)
			}
		}

		static var versionIdentifier = Schema.Version(1, 0, 0)

		static var models: [any PersistentModel.Type] {
			[Lexem.self, Points.self]
		}
	}

	struct Schema2: VersionedSchema {
		@Model
		public class Lexem: Equatable, Identifiable {
			public var id: UUID = UUID()

			public var word: String

			@Attribute(.transformable(by: TranslationValueTransformer.self))
			public var translations: [String]

			@Attribute(.transformable(by: GenderValueTransformer.self))
			public var gender: Gender?

			public var imageUrl: String? = nil

			public required init(id: UUID = UUID(), word: String, translations: [String], gender: Gender?, imageUrl: String? = nil) {
				self.id = id
				self.word = word
				self.translations = translations
				self.gender = gender
				self.imageUrl = imageUrl
			}

			func migrate() -> LatestLexem {
				return .init(id: id, word: word, translations: translations, gender: gender, image: nil)
			}
		}

		static var versionIdentifier = Schema.Version(1, 1, 0)

		static var models: [any PersistentModel.Type] {
			[Lexem.self, Points.self]
		}

		static func migrationStage() -> MigrationStage {
			return .custom(fromVersion: Schema1.self, toVersion: Schema2.self, willMigrate: nil) { context in
				let fetchDescriptor = FetchDescriptor<Lexem>()
				let lexemes = (try? context.fetch(fetchDescriptor)) ?? []
				lexemes.forEach { lexem in
					lexem.id = UUID()
				}
				try? context.save()
			}
		}
	}

	struct Schema3: VersionedSchema {
		@Model
		public class Lexem: Equatable, Identifiable {
			public var id: UUID = UUID()

			public var word: String

			@Attribute(.transformable(by: TranslationValueTransformer.self))
			public var translations: [String]

			@Attribute(.transformable(by: GenderValueTransformer.self))
			public var gender: Gender?

			public var image: UnsplashImage? = nil
			
			public required init(
				id: UUID = UUID(),
				word: String,
				translations: [String],
				gender: Gender?,
				image: UnsplashImage? = nil,
			) {
				self.id = id
				self.word = word
				self.translations = translations
				self.gender = gender
				self.image = image
			}

			func migrate() -> LatestLexem {
				return .init(id: id, word: word, translations: translations, gender: gender, image: nil)
			}
		}

		static var versionIdentifier = Schema.Version(2, 0, 0)

		static var models: [any PersistentModel.Type] {
			[Lexem.self, Points.self]
		}

		static func migrationStage() -> MigrationStage {
			return .lightweight(fromVersion: Schema2.self, toVersion: Schema3.self)
		}
	}
	
	struct Schema4: VersionedSchema {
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
                addDate: Date = Date.now,
            ) {
                self.id = id
                self.word = word
                self.translations = translations
                self.gender = gender
                self.image = image
                self.addDate = addDate
            }
            
        }
		static var versionIdentifier = Schema.Version(2, 1, 0)

		static var models: [any PersistentModel.Type] {
			[Lexem.self, Points.self]
		}

		static func migrationStage() -> MigrationStage {
			return .lightweight(fromVersion: Schema3.self, toVersion: Schema4.self)
		}
	}
    
    struct Schema5: VersionedSchema {
        static var versionIdentifier = Schema.Version(3, 0, 0)

        static var models: [any PersistentModel.Type] {
            [Lexem.self, Points.self]
        }

        static func migrationStage() -> MigrationStage {
            return .lightweight(fromVersion: Schema4.self, toVersion: Schema5.self)
        }
    }

	static var stages: [MigrationStage] {
		[
			Schema2.migrationStage(),
			Schema3.migrationStage(),
            Schema4.migrationStage(),
			Schema5.migrationStage()
		]
	}
}
