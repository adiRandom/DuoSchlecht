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
	private var lexemes: [Lexem] = []
	
	func updateLexemes(lexemes: [Lexem], currentLexemIndex: Int = 0) {
		self.lexemes = lexemes
		
		let pageIndex = currentLexemIndex % pageSize
		loadPage(page: pageIndex)
	}
	
	private func loadPage(page: Int) {
		let start = page * pageSize > lexemes.count ? lexemes.count : page * pageSize
		let end = (page + 1) * pageSize > lexemes.count ? lexemes.count : (page + 1) * pageSize
			
		if start == end {
			// Preloaded images for all lexemes
			return
		}
		
		let page = lexemes[start ..< end]
		
		Task {
			let images = await page.asyncMap { lexem in await lexem.getImage() }
			downloadResources(images: images)
		}
	}
	
	private func downloadResources(images: [UnsplashImage?]) {
		Task {
			let urls: [URL] = images.compactMap { image in
				guard let url = image?.url else { return nil }
				return URL(string: url)
			}
			
            ImagePrefetcher(urls: urls).start()
		}
	}
	
	private func downloadImageModel(for lexem: Lexem) async -> UnsplashImage? {
		return await UnsplashService.shared?.getImage(lexem: lexem)
	}
	
	func preloadPage(currentLexemIndex index: Int) {
		let pageIndex = index % pageSize
		if pageIndex > threshold {
			loadPage(page: pageIndex + 1)
		}
	}
}
