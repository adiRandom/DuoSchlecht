//
//  CircularProgressBar.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 02.02.2025.
//
import SwiftUI

struct CircularProgressBar: View {
	var progress: Double // Progress from 0.0 to 1.0
	var lineWidth: CGFloat = 10
	var backgroundColor: Color = Color.gray.opacity(0.3)
    var foregroundColor: Color = .accent
	var size: CGFloat = 100
	
	var body: some View {
		ZStack {
			Circle()
				.stroke(backgroundColor, lineWidth: lineWidth)
			
			Circle()
				.trim(from: 0, to: CGFloat(progress))
				.stroke(foregroundColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
				.rotationEffect(.degrees(-90))
				.animation(.easeInOut(duration: 0.5), value: progress)
		}
		.frame(width: size, height: size)
	}
}
