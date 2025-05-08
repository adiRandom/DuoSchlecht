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
	
	private static let KNOWN_WORDS_ONLY_KEY = "knownWords"
	
	private static let DID_LOAD_BACKUP = "didLoadBackup"
	
	private static let ALLOW_CELLULAR_DOWNLOAD = "allowCelular"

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

	static var knownWordsOnly: Bool {
		get {
			UserDefaults.standard.object(forKey: KNOWN_WORDS_ONLY_KEY) as? Bool ?? true
		}

		set {
			UserDefaults.standard.set(newValue, forKey: KNOWN_WORDS_ONLY_KEY)
		}
	}
	
	static var didLoadBackup: Bool {
		get {
			UserDefaults.standard.object(forKey: DID_LOAD_BACKUP) as? Bool ?? false
		}
		
		set {
			UserDefaults.standard.set(newValue, forKey: DID_LOAD_BACKUP)
		}
	}
	
	static var allowCelularDownload: Bool? {
		get {
			UserDefaults.standard.object(forKey: ALLOW_CELLULAR_DOWNLOAD) as? Bool
		}
		
		set {
			UserDefaults.standard.set(newValue, forKey: ALLOW_CELLULAR_DOWNLOAD)
		}
	}
}
