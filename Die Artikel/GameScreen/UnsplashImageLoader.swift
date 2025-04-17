//
//  UnsplashImageLoader.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 15.03.2025.
//

import Foundation
import Kingfisher

private let pageSize: Int = 20
private let threshold: Int = 5

class UnsplashImageLoader {
	private let unsplashService = try? UnsplashService()
	private let lexemes: [Lexem]
	private var cache: [Lexem: UnsplashImage?] = [:]
	
	init(lexemes: [Lexem]) {
		self.lexemes = lexemes
		loadPage(page: 0)
	}
	
	private func loadPage(page: Int) {
		let start = page * pageSize > lexemes.count ? lexemes.count : page * pageSize
		let end = (page + 1) * pageSize > lexemes.count ? lexemes.count : (page + 1) * pageSize
		
		if start == end{
			// Preloaded images for all lexemes
			return
		}
		
		let page = lexemes[start ..< end]
		
		Task {
			let images = await page.asyncMap { lexem in
				(lexem, await self.downloadImageModel(for: lexem))
			}
			
			downloadResources(images: images.map(\.1))
			
			images.forEach { lexem, image in
				self.cache[lexem] = image
			}
		}
	}
	
	private func downloadResources(images: [UnsplashImage?]) {
		Task {
			let urls: [URL] = images.compactMap { image in
				guard let url = image?.url else { return nil }
				return URL(string: url)!
			}
			
			ImagePrefetcher(urls: urls).start()
		}
	}
	
	private func downloadImageModel(for lexem: Lexem) async -> UnsplashImage? {
		let query = lexem.translations[0]
		return await unsplashService?.getImage(query: query)
	}
	
	func getImage(for lexem: Lexem, index: Int) async -> UnsplashImage? {
		handlePreloadNextPage(for: index)
		
		if let cachedImage = cache[lexem] {
			return cachedImage
		} else {
			let image = await downloadImageModel(for: lexem)
			
			if let image = image {
				cache[lexem] = image
				return image
			}
		}
		
		return nil
	}
	
	private func handlePreloadNextPage(for index: Int) {
		let pageIndex = index % pageSize
		if pageIndex > threshold {
			loadPage(page: pageIndex + 1)
		}
	}
}
