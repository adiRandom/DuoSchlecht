//
//  ContentView.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 19.01.2025.
//

import SwiftUI
import SwiftData

struct ContentView: View {

    var body: some View {
		VStack(alignment: .center){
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
