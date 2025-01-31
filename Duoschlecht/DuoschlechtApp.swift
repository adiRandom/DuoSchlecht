//
//  DuoschlechtApp.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 19.01.2025.
//

import SwiftUI
import SwiftData
import datalib

@main
struct DuoschlechtApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
		.modelContainer(DatabaseManager.shared.container)
    }
}
