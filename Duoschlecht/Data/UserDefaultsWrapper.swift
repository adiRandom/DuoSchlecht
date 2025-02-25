//
//  UserDefaultsWrapper.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 25.02.2025.
//

import SwiftUI

class UserDefaultsWrapper{
	static private let LAST_TIME_KEY = "lastTime"
	static private let TIME_DEFAULT: Int = 90 // s
	
	static private let WORDS_KEY = "words"
	static private let WORDS_DEFAULT = 10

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
}
