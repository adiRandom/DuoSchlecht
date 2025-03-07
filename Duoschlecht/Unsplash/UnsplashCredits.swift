//
//  UnsplashCredits.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.03.2025.
//

import SwiftUI
struct UnsplashCredits: View {
	let unsplashImage: UnsplashImage

	var body: some View {
		HStack(alignment: .center) {
			Text("Image by ")
				.foregroundStyle(.gray)
				.font(.system(size: 8, weight: Font.Weight.light))
			Link(unsplashImage.author, destination: URL(string: unsplashImage.authorUrl)!)
				.foregroundStyle(.blue)
				.font(.system(size: 8, weight: Font.Weight.light))
				.padding([.leading, .trailing], -8)
			Text(" powerd by ")
				.foregroundStyle(.gray)
				.font(.system(size: 8, weight: Font.Weight.light))
			Link("Unsplash", destination: URL(string: unsplashImage.unsplashUrl)!)
				.foregroundStyle(.blue)
				.font(.system(size: 8, weight: Font.Weight.light))
				.padding([.leading, .trailing], -8)
		}
	}
}


#Preview {
	UnsplashCredits(unsplashImage: UnsplashImage(author: "Adrian", authorUrl: "https://google.com", url: "https://google.com", unsplashUrl: "https://google.com"))
}
