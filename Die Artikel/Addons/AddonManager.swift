//
//  AddonManager.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 16.04.2025.
//

import Foundation

private let BEGIN_USER = "begin_user"

class AddonManager{
	static let shared = AddonManager()
	
	func markUserAsBeginUser(){
		NSUbiquitousKeyValueStore.default.set(true, forKey: BEGIN_USER)
	}
	
	func isBeginUser() -> Bool{
		return NSUbiquitousKeyValueStore.default.bool(forKey: BEGIN_USER)
	}
	
	private init(){
		
	}
}
