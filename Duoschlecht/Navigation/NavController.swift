//
//  NavController.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import SwiftUI

@Observable class NavController {
	var path: NavigationPath

	init() {
		self.path = NavigationPath()
	}
	
	func navigateTo(data: any NavPath){
		path.append(data)
	}
	
	func navigateBack(){
		path.removeLast()
	}
}
