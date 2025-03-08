//
//  UserDefaultsWrapper.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 25.02.2025.
//

import SwiftUI

class UserDefaultsWrapper {
	private static let LAST_TIME_KEY = "lastTime"
	private static let TIME_DEFAULT: Int = 90 // s

	private static let WORDS_KEY = "words"
	private static let WORDS_DEFAULT = 10

	private static let LAST_SYNC_TIME = "lastSyncTime"

	static var lastTime: Int {
		get {
			UserDefaults.standard.object(forKey: LAST_TIME_KEY) as? Int ?? TIME_DEFAULT
		}
		set {
			UserDefaults.standard.set(newValue, forKey: LAST_TIME_KEY)
		}
	}

	static var words: Int {
		get {
			UserDefaults.standard.object(forKey: WORDS_KEY) as? Int ?? WORDS_DEFAULT
		}
		set {
			UserDefaults.standard.set(newValue, forKey: WORDS_KEY)
		}
	}

	static var lastSyncTime: Date? {
		get {
			UserDefaults.standard.object(forKey: LAST_SYNC_TIME) as? Date
		}
		set {
			UserDefaults.standard.set(newValue, forKey: LAST_SYNC_TIME)
		}
	}
}
