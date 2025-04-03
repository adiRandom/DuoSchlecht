//
//  LexemDictioanryQuer.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.03.2025.
//

private let NOUNS_FILE_NAME = "nouns"
typealias WordMap = [String: [Noun]]

import Foundation
import SwiftData
import SwiftUI

private func loadNounsFromFile() -> [String: [Noun]] {
	guard let jsonData = NSDataAsset(name: NOUNS_FILE_NAME)?.data else {
		print("Failed to load JSON from assets")
		return [:]
	}

	do {
		let nouns = try JSONDecoder().decode([Noun].self, from: jsonData)
		return nouns.reduce(into: [:]) { result, noun in
			if result[noun.german.lowercased()] == nil {
				result[noun.german.lowercased()] = [noun]
			} else {
				result[noun.german.lowercased()]?.append(noun)
			}
		}
	} catch {
		print("Error parsing JSON: \(error)") 
		return [:]
	}
}

extension LexemDictionary {
	static func load() -> [Lexem] {
		let allNouns = loadNounsFromFile()
		print(allNouns.count)
		return allNouns.flatMap { _, nounGroup in mapNounGroupToLexemDto(nounGroup) }
	}

	private static func mapNounGroupToLexemDto(_ nounGroup: [Noun]) -> [Lexem] {
		let word = nounGroup[0].german
		let translationsForGender = nounGroup.reduce(into: [:]) { result, noun in
			result[noun.gender] = (result[noun.gender] ?? []) + [noun.english]
		}

		return translationsForGender.map { key, value in
			Lexem(word: word, translations: value, gender: key)
		}.sorted {
			$0.word < $1.word
		}
	}
}
