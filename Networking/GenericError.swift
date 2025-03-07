//
//  Error.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 27.01.2025.
//

public struct GenericError: Error{
	let message: String
	
	public init(message: String){
		self.message = message
	}
}
