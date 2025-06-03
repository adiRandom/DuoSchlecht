//
//  ImageAnalyzer.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 14.03.2025.
//
import AVFoundation
import FirebaseAnalytics
import Foundation
import MLKitTextRecognition
import MLKitVision
import UIKit

class ImageAnalyzer {
	private let textRecognizer: TextRecognizer

	init() {
		let latinOptions = TextRecognizerOptions()
		self.textRecognizer = TextRecognizer.textRecognizer(options: latinOptions)
	}
	
	/// Recognizes text in an image using ML Kit
	func recognizeText(in image: UIImage, log: Bool = true) async throws -> Set<String> {
		if log {
			Analytics.logEvent("image_analyses", parameters: [:])
		}

		guard let cgImage = image.cgImage else {
			return []
		}
		
		// Convert UIImage to VisionImage for ML Kit
		let visionImage = VisionImage(image: image)
		visionImage.orientation = image.imageOrientation
		
		// Perform text recognition
		return try await withCheckedThrowingContinuation { continuation in
			self.textRecognizer.process(visionImage) { result, error in
				if let error = error {
					continuation.resume(throwing: VideoAnalyzerError.textRecognitionError(error))
					return
				}
				
				guard let textBlocks = result?.blocks else {
					continuation.resume(returning: [])
					return
				}
				
				// Process recognized text and filter for German words
				var germanWords = Set<String>()
				for block in textBlocks {
					for line in block.lines {
						for element in line.elements {
							// Filter for German words
							let word = element.text.trimmingCharacters(in: .punctuationCharacters)
                            
                            // Noun formatting
                            let formatedWord = word.lowercased().capitalized
							if
								word.count > 1
							{
								germanWords.insert(word)
							}
						}
					}
				}
				
				continuation.resume(returning: germanWords)
			}
		}
	}
}
