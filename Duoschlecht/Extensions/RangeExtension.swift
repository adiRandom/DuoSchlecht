//
//  RangeExtension.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//


extension Range<Int>{
	func map<T>(_ transform: (Int) -> T) -> [T] {
		var result = [T]()
		for i in self {
			result.append(transform(i))
		}
		
		return result
	}
}
