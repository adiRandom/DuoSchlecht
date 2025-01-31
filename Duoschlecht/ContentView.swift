//
//  ContentView.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 19.01.2025.
//

import datalib
import SwiftData
import SwiftUI

struct ContentView: View {
	@Query
	var lexemes: [Lexem]

	var body: some View {
		VStack(alignment: .center) {
			Text("Known words:")

			ScrollView {
				ForEach(lexemes) { lexem in
					Text(lexem.word)
				}
			}
			Button("Open Duolingo") {
				if let url = URL(string: "https://www.duolingo.com/practice-hub/words") {
					UIApplication.shared.open(url, options: [:], completionHandler: nil)
				}
			}
		}
	}
}

#Preview {
	ContentView()
}
