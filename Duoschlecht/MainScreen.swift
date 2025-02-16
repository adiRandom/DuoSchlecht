//
//  MainScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftUI
import SwiftData

struct MainScreen: View {
	@Environment(NavController.self) var navController: NavController
	@Query var points: [Points]
	
	var body: some View {
		VStack(spacing: 16.0) {
			Text("\(points.count)")
			GameModeButton(gameMode: .Quick) {
				navController.navigateTo(data: NavPaths.QuickGame())
			}
			GameModeButton(gameMode: .TimeAttack) {
				navController.navigateTo(data: NavPaths.TimeAttack())
			}
			GameModeButton(gameMode: .Infinite) {
				navController.navigateTo(data: NavPaths.Infinite())
			}
		}
		.padding([.leading, .trailing], 12.0)
	}
}
