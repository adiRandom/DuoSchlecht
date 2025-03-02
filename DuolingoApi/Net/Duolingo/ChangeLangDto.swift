//
//  ChangeLangDto.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 27.01.2025.
//

struct ChangeLangDto: Encodable {
	let signal: String? = nil
	let fromLanguage: String = "en"
	let learningLanguage: String = "de"
}
