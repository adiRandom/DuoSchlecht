//
//  MainScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.02.2025.
//

import Foundation
import SwiftData
import SwiftUI
import PhotosUI
import AVFoundation
import MLKitTextRecognition

struct MainScreen: View {
	@Environment(NavController.self) var navController: NavController
	@Query private var points: [Points]
	@State private var selectedGameMode: GameMode?
	@State private var wordsForGamemode: Int = UserDefaultsWrapper.words
	@State private var timeForGamemode: Int = UserDefaultsWrapper.lastTime
	@State private var selectedItem: PhotosPickerItem?
	@State private var isVideoProcessing = false
	@State private var detectedWords: Set<String> = []

	private var showSelectorForQuickGame: Binding<Bool> {
		Binding {
			selectedGameMode == .Quick
		} set: { newValue in
			selectedGameMode = newValue ? .Quick : nil
		}
	}

	private var showSelectorForTimeAttack: Binding<Bool> {
		Binding {
			selectedGameMode == .TimeAttack
		} set: { newValue in
			selectedGameMode = newValue ? .TimeAttack : nil
		}
	}

	@State private var errorMessage: String?
	@State private var showError: Bool = false
	
	func processVideo(videoData: Data) async {
		// Create a temporary file to store the video
		let tempDirectory = FileManager.default.temporaryDirectory
		let tempFileURL = tempDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("mp4")
		
		do {
			try videoData.write(to: tempFileURL)
			
			// Process the video with VideoAnalyzer
			let analyzer = VideoAnalyzer()
			let words = try await analyzer.analyzeVideo(at: tempFileURL)
			
			// Update UI on main thread
			await MainActor.run {
				self.detectedWords = words
				print("Detected \(words.count) words: \(words)")
				self.isVideoProcessing = false
			}
			
			// Clean up temporary file
			try? FileManager.default.removeItem(at: tempFileURL)
		} catch let error as VideoAnalyzerError {
			// Handle specific video analyzer errors
			await MainActor.run {
				switch error {
				case .fileAccessError:
					errorMessage = "Could not access the video file."
				case .invalidVideo:
					errorMessage = "The selected video is invalid or corrupted."
				case .processingError(let message):
					errorMessage = "Error processing video: \(message)"
				case .textRecognitionError:
					errorMessage = "Text recognition failed."
				case .frameExtractionError:
					errorMessage = "Could not extract frames from the video."
				}
				showError = true
				isVideoProcessing = false
			}
		} catch {
			// Handle generic errors
			print("Error processing video: \(error)")
			await MainActor.run {
				errorMessage = "An unexpected error occurred: \(error.localizedDescription)"
				showError = true
				isVideoProcessing = false
			}
		}
	}
	
	var body: some View {
		VStack(spacing: 16.0) {
			SyncBanner()
				.padding([.bottom], 16.0)
			GameModeButton(gameMode: .Quick) {
				selectedGameMode = .Quick
			}
			GameModeButton(gameMode: .TimeAttack) {
				selectedGameMode = .TimeAttack
			}
			GameModeButton(gameMode: .Infinite) {
				navController.navigateTo(data: NavPaths.Infinite())
			}
			
			PhotosPicker(selection: $selectedItem, matching: .videos) {
				Text("Analyze Video")
					.padding()
					.foregroundColor(.white)
					.frame(minWidth: 200)
					.background(Color.blue)
					.cornerRadius(8)
			}
			.padding(.top, 20)
			.onChange(of: selectedItem) { oldValue, newValue in
				if let newItem = newValue {
					isVideoProcessing = true
					Task {
						if let videoData = try? await newItem.loadTransferable(type: Data.self) {
							await processVideo(videoData: videoData)
						}
						isVideoProcessing = false
					}
				}
			}
			
			if isVideoProcessing {
				ProgressView("Processing video...")
					.padding()
			}
			
			if !detectedWords.isEmpty {
				VStack {
					Text("Detected \(detectedWords.count) German words")
						.font(.headline)
						.padding(.bottom, 4)
					
					if detectedWords.count > 0 {
						ScrollView {
							LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
								ForEach(Array(detectedWords).sorted(), id: \.self) { word in
									Text(word)
										.padding(8)
										.background(Color.gray.opacity(0.2))
										.cornerRadius(4)
								}
							}
							.padding()
						}
						.frame(maxHeight: 200)
					}
				}
				.padding()
				.background(Color.blue.opacity(0.1))
				.cornerRadius(8)
				.padding(.horizontal)
			}
		}
		.padding([.leading, .trailing], 12.0)
		.selectorSheetForQuickGame(isPresented: showSelectorForQuickGame, words: $wordsForGamemode, navController: navController)
		.selectorSheetForTimeAttack(isPresented: showSelectorForTimeAttack, time: $timeForGamemode, navController: navController)
		.alert("Video Analysis Error", isPresented: $showError) {
			Button("OK") {
				showError = false
				errorMessage = nil
			}
		} message: {
			Text(errorMessage ?? "An unknown error occurred.")
		}
	}
}
