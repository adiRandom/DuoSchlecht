//
//  DateExtension.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.02.2025.
//
import Foundation

extension Date {
	static func nowMs() -> Int64 {
		return Int64(Date().timeIntervalSince1970 * 1000)
	}
}
