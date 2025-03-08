//
//  DuolingoSmallButton.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 08.03.2025.
//

import SwiftUI

struct DuolingoSmallButton: View {
	let text: String
	let action: ()->Void
	
	init(_ text: String, _ action: @escaping ()->Void){
		self.text = text
		self.action = action
	}
	
	var body: some View{
		Button(action: {
			action()
		}) {
			Text(text)
				.foregroundStyle(Color.white)
				.padding([.top,.bottom], 8)
				.padding([.leading, .trailing], 24)
				.frame(height: 32)
				.background(Color.duolingo)
				.cornerRadius(8.0)
		}.backgroundStyle(Color.duolingo)
	}
}
