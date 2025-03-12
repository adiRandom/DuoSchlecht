//
//  VideoAnalyzer.swift
//  Duoschlecht
//
//  Created by Claude on 09.03.2025.
//

import AVFoundation
import Foundation
import MLKitTextRecognition
import MLKitVision
import UIKit

class VideoAnalyzer {
	private let textRecognizer: TextRecognizer
	private let sampleRate = 0.016 // Extract one frame every 1 second
	private let maxConcurrentFrames = 5 // Process up to 5 frames in parallel
    
	init() {
		// Initialize the ML Kit text recognizer with Latin script options
		let latinOptions = TextRecognizerOptions()
		self.textRecognizer = TextRecognizer.textRecognizer(options: latinOptions)
	}
    
	/// Analyzes a video and extracts German text from its frames
	/// - Parameter videoURL: The URL to the video file
	/// - Returns: A set of detected German words
	func analyzeVideo(at videoURL: URL) async throws -> Set<String> {
		do {
			let asset = AVURLAsset(url: videoURL)
			let duration = try await asset.load(.duration)
			let durationSeconds = CMTimeGetSeconds(duration)
            
			if durationSeconds <= 0 {
				throw VideoAnalyzerError.invalidVideo
			}
            
			// Calculate frames to extract based on the sample rate
			let totalFramesToExtract = Int(durationSeconds / sampleRate)
			print("Video duration: \(durationSeconds)s, extracting \(totalFramesToExtract) frames")
            
			var detectedWords = Set<String>()
			var processedFrames = 0
            
			// Process frames in batches to limit concurrency
			for batchStart in stride(from: 0, to: totalFramesToExtract, by: maxConcurrentFrames) {
				let batchEnd = min(batchStart + maxConcurrentFrames, totalFramesToExtract)
				let batch = batchStart ..< batchEnd
                
				print("Processing batch \(batchStart) to \(batchEnd - 1)")
                
				// Process frames in this batch concurrently
				let batchResults = try await withThrowingTaskGroup(of: (Int, Set<String>).self) { group in
					for frameIndex in batch {
						let time = CMTime(seconds: Double(frameIndex) * sampleRate, preferredTimescale: 600)
                        
						group.addTask {
							do {
								// Extract the image for this time
								let image = try await self.extractFrame(from: asset, at: time)
                                
								// Process the image with ML Kit
								let words = try await self.recognizeText(in: image)
								return (frameIndex, words)
							} catch {
								print("Error processing frame \(frameIndex): \(error)")
								return (frameIndex, [])
							}
						}
					}
                    
					// Collect results from all tasks
					var results = Set<String>()
					for try await (frameIndex, wordsInFrame) in group {
						processedFrames += 1
						print("Frame \(frameIndex): Found \(wordsInFrame.count) words")
						results.formUnion(wordsInFrame)
					}
					return results
				}
                
				// Merge results from this batch
				detectedWords.formUnion(batchResults)
				print("After batch: Total unique words: \(detectedWords.count)")
			}
            
			print("Processed \(processedFrames)/\(totalFramesToExtract) frames, found \(detectedWords.count) unique words")
			return detectedWords
            
		} catch let error as VideoAnalyzerError {
			throw error
		} catch {
			throw VideoAnalyzerError.processingError(error.localizedDescription)
		}
	}
    
	/// Extracts a single frame from a video at the specified time
	private func extractFrame(from asset: AVAsset, at time: CMTime) async throws -> UIImage {
		do {
			let generator = AVAssetImageGenerator(asset: asset)
			generator.appliesPreferredTrackTransform = true
			generator.requestedTimeToleranceBefore = .zero
			generator.requestedTimeToleranceAfter = .zero
            
			let cgImage = try await generator.image(at: time).image
			return UIImage(cgImage: cgImage)
		} catch {
			throw VideoAnalyzerError.frameExtractionError(error)
		}
	}
    
	/// Recognizes text in an image using ML Kit
	private func recognizeText(in image: UIImage) async throws -> Set<String> {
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
