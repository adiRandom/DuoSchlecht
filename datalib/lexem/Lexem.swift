//
//  Lexem.swift
//
//
//  Created by Adrian Pascu on 29.01.2025.
//
import SwiftData

class TranslationValueTransformer: ValueTransformer {
	override func transformedValue(_ value: Any?) -> Any? {
		guard let array = value as? [String] else { return nil }
		let arrAsString = array.joined(separator: ",") as NSString

		do {
			return try NSKeyedArchiver.archivedData(withRootObject: arrAsString, requiringSecureCoding: true)
		} catch {
			return nil
		}
	}

	override func reverseTransformedValue(_ value: Any?) -> Any? {
		guard let data = value as? Data else { return nil }
		do {
			guard let string = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data as Data) as? String else { return nil }
			return string.components(separatedBy: ",")
		} catch {
			return nil
		}
	}

	override class func transformedValueClass() -> AnyClass {
		return NSArray.self
	}

	override class func allowsReverseTransformation() -> Bool {
		return true
	}

	static func register() {
		let transformer = TranslationValueTransformer()
		let name = NSValueTransformerName(rawValue: String(describing: TranslationValueTransformer.self))
		ValueTransformer.setValueTransformer(transformer, forName: name)
	}
}

public enum Gender: String, Codable {
	case Male
	case Female
	case Neuter
}

public struct LexemDto {
	let text: String
	let translations: [String]

	public init(text: String, translations: [String]) {
		self.text = text
		self.translations = translations
	}
}

class GenderValueTransformer: ValueTransformer {
	override func reverseTransformedValue(_ value: Any?) -> Any? {
		guard let data = value as? Data else { return nil }
		do {
			guard let string = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data as Data) as? String else { return nil }
			return Gender(rawValue: string)
		} catch {
			return nil
		}
	}

	override func transformedValue(_ value: Any?) -> Any? {
		guard let gender = value as? Gender else { return nil }

		do {
			return try NSKeyedArchiver.archivedData(withRootObject: gender.rawValue, requiringSecureCoding: true)
		} catch {
			return nil
		}
	}

	override class func transformedValueClass() -> AnyClass {
		return NSObject.self
	}

	override class func allowsReverseTransformation() -> Bool {
		return true
	}

	static func register() {
		let transformer = GenderValueTransformer()
		let name = NSValueTransformerName(rawValue: String(describing: GenderValueTransformer.self))
		ValueTransformer.setValueTransformer(transformer, forName: name)
	}
}

@Model
public final class Lexem {
	@Attribute(.unique)
	public var word: String

	@Attribute(.transformable(by: TranslationValueTransformer.self))
	public var translations: [String]

	@Attribute(.transformable(by: GenderValueTransformer.self))
	public var gender: Gender?

	init(word: String, translations: [String], gender: Gender?) {
		self.word = word
		self.translations = translations
		self.gender = gender
	}
}
