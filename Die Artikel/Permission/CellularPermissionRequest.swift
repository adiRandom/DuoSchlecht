//
//  CellularPermissionRequest.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 04.05.2025.
//

import Combine
import Network

class CellularPermissionRequest {
	static let requestQueue = PassthroughSubject<Void, Never>()
	private static let responseQueue = PassthroughSubject<Bool, Never>()
	
	static func request() async -> Bool {
		if UserDefaultsWrapper.allowCelularDownload != nil {
			return UserDefaultsWrapper.allowCelularDownload!
		}
		
		await MainActor.run{
			requestQueue.send(())
		}
		let permission = await responseQueue.sinkFirst()
		UserDefaultsWrapper.allowCelularDownload = permission
		
		return permission
	}
	
	@MainActor
	static func onCompolete(_ result: Bool) {
		responseQueue.send(result)
	}
	
	static func isOnCellular()-> Bool{
		let monitor = NWPathMonitor()
		return monitor.currentPath.status == .satisfied && monitor.currentPath.usesInterfaceType(.cellular)
	}
}
