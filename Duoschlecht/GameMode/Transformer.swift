//
//  Transformer.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 15.02.2025.
//
import Foundation
import datalib

class GameModeValueTransformer: BaseValueTransformer {
	override func reverseTransformedValue(_ value: Any?) -> Any? {
		guard let data = value as? Data else { return nil }
		do {
			guard let string = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data as Data) as? String else { return nil }
			return GameMode(rawValue: string)
		} catch {
			return nil
		}
	}

	override func transformedValue(_ value: Any?) -> Any? {
		guard let gameMode = value as? GameMode else { return nil }

		do {
			return try NSKeyedArchiver.archivedData(withRootObject: gameMode.rawValue, requiringSecureCoding: true)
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

	override func register() {
		let name = NSValueTransformerName(rawValue: String(describing: GameModeValueTransformer.self))
		ValueTransformer.setValueTransformer(self, forName: name)
	}
}
