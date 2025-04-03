//
//  ImageCard.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.03.2025.
//

import Kingfisher
import SwiftUI

struct ImageCard: View {
	let imageURL: URL?

	var body: some View {
		VStack {
			KFImage.url(imageURL)
				.fade(duration: 0.5)
				.setProcessor(ResizingImageProcessor(referenceSize: CGSize(width: 208, height: 208), mode: .aspectFit))
				.placeholder{
					VStack{}
					.frame(width: 208, height: 208)
					.background(Color.cardGray)
				}
				.scaledToFit()
				.frame(idealWidth: 208, maxHeight: 208)
				.clipShape(.rect(cornerRadius: 8.0))
		}
		.padding([.leading, .trailing, .top, .bottom], 8.0)
		.clipShape(RoundedRectangle(cornerRadius: 8.0))
		.overlay(
			RoundedRectangle(cornerRadius: 8.0)
				.stroke(Color.cardStroke, lineWidth: 2.0)
		)
	}
}

#Preview {
	ImageCard(imageURL: URL(string: "https://images.unsplash.com/photo-1576097449798-7c7f90e1248a?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3MDkyMjV8MHwxfHJhbmRvbXx8fHx8fHx8fDE3NDEzNjgxMTl8&ixlib=rb-4.0.3&q=80&w=1080")!
	)
}
