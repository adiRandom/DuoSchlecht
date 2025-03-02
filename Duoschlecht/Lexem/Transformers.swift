//
//  Transformers.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 31.01.2025.
//

import Foundation

public class TranslationValueTransformer: BaseValueTransformer {
	public override func transformedValue(_ value: Any?) -> Any? {
		guard let array = value as? [String] else { return nil }
		let arrAsString = array.joined(separator: ",") as NSString

		do {
			return try NSKeyedArchiver.archivedData(withRootObject: arrAsString, requiringSecureCoding: true)
		} catch {
			return nil
		}
	}

	public override func reverseTransformedValue(_ value: Any?) -> Any? {
		guard let data = value as? Data else { return nil }
		do {
			guard let string = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data as Data) as? String else { return nil }
			return string.components(separatedBy: ",")
		} catch {
			return nil
		}
	}

	public override class func transformedValueClass() -> AnyClass {
		return NSArray.self
	}

	public override class func allowsReverseTransformation() -> Bool {
		return true
	}

	public override func register() {
		let name = NSValueTransformerName(rawValue: String(describing: TranslationValueTransformer.self))
		ValueTransformer.setValueTransformer(self, forName: name)
	}
}

public class GenderValueTransformer: BaseValueTransformer {
	public override func reverseTransformedValue(_ value: Any?) -> Any? {
		guard let data = value as? Data else { return nil }
		do {
			guard let string = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data as Data) as? String else { return nil }
			return Gender(rawValue: string)
		} catch {
			return nil
		}
	}

	public override func transformedValue(_ value: Any?) -> Any? {
		guard let gender = value as? Gender else { return nil }

		do {
			return try NSKeyedArchiver.archivedData(withRootObject: gender.rawValue, requiringSecureCoding: true)
		} catch {
			return nil
		}
	}

	public override class func transformedValueClass() -> AnyClass {
		return NSObject.self
	}

	public override class func allowsReverseTransformation() -> Bool {
		return true
	}

	public override func register() {
		let name = NSValueTransformerName(rawValue: String(describing: GenderValueTransformer.self))
		ValueTransformer.setValueTransformer(self, forName: name)
	}
}
