//
//  VideoAnalyzer.swift
//  Duoschlecht
//
//  Created by Claude on 09.03.2025.
//

import AVFoundation
import Combine
import FirebaseAnalytics
import Foundation
import MLKitTextRecognition
import MLKitVision
import UIKit

class VideoAnalyzer {
    private let frameAnalyzer: ImageAnalyzer = .init()
    private let maxConcurrentFrames = 10 // Process up to 5 frames in parallel
	
    private static let SAMPLE_RATE = 0.032 // 30 FPS
    private static let ADVANCE_SAMPLE_RATE = 0.016 // 60 FPS
	
    let currentProgress = CurrentValueSubject<Float, Never>(0)
    let totalFrames = CurrentValueSubject<Int, Never>(0)
	
    /// Analyzes a video and extracts German text from its frames
    /// - Parameter videoURL: The URL to the video file
    /// - Returns: A set of detected German words
    func analyzeVideo(at videoURL: URL, useAdvanceDetection: Bool) async throws -> Set<String> {
        Analytics.logEvent("video_analysis", parameters: [:])
        currentProgress.value = 0
		
        do {
            let asset = AVURLAsset(url: videoURL)
            let duration = try await asset.load(.duration)
            let durationSeconds = CMTimeGetSeconds(duration)
            
            if durationSeconds <= 0 {
                throw VideoAnalyzerError.invalidVideo
            }
            
            let sampleRate = useAdvanceDetection ? VideoAnalyzer.ADVANCE_SAMPLE_RATE : VideoAnalyzer.SAMPLE_RATE
            // Calculate frames to extract based on the sample rate
            let totalFramesToExtract = Int(durationSeconds / sampleRate)
            totalFrames.value = totalFramesToExtract
            
            // we add +1 to account for the final aggregation step
            let progressPerFrame = 1 / Float(totalFramesToExtract + 1)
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
                                let words = try await self.frameAnalyzer.recognizeText(in: image, log: false)
                                
                                // Format words in german noun format
                                let formatedWords = Set(words.map { $0.lowercased().capitalized })
								
                                self.currentProgress.value = self.currentProgress.value + progressPerFrame
                                return (frameIndex, formatedWords)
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
                
                print("Current set - \(detectedWords)")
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
}
