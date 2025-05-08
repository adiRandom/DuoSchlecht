//
//  UnsplashImage.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.03.2025.
//
import SwiftData

public struct UnsplashImage: Codable {
	let author: String
	let authorUrl: String
	let url: String
	let unsplashUrl: String
	
	init(author: String, authorUrl: String, url: String, unsplashUrl: String) {
		self.author = author
		self.authorUrl = authorUrl
		self.url = url
		self.unsplashUrl = unsplashUrl
	}
}
