//
//  Header.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 22.02.2025.
//
import SwiftUI

struct GameScreenHeader: View {
    let correctAnswers: Int
    let answeredQuetions: Int
    let totalQuetions: Int
    let gameMode: GameMode
    let timeAttackTimer: TimeAttackTimer?
    let points: Int

    @State
    var correctFontSize: CGFloat = REGULAR_CORRECT_SIZE
    func onCorrectIncrement() {
        withAnimation(.snappy(duration: CORRECT_ANSWER_ANIMATION_DURATION)) {
            correctFontSize = LARGE_CORRECT_SIZE
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + CORRECT_ANSWER_ANIMATION_DURATION + CORRECT_ANSWER_ANIMATION_HOLD_DURATION) {
            withAnimation(.snappy(duration: CORRECT_ANSWER_ANIMATION_DURATION)) {
                correctFontSize = REGULAR_CORRECT_SIZE
            }
        }
    }

    var progress: Float {
        switch gameMode {
        case .Infinite:
            return 0.0
        case .TimeAttack:
            return timeAttackTimer?.progress ?? 0.0
        case .Quick:
            return Float(answeredQuetions) / Float(totalQuetions)
        }
    }

    var progressText: String {
        switch gameMode {
        case .Infinite:
            return ""
        case .TimeAttack:
            guard let remainingTime = timeAttackTimer?.remainingTime else {
                return ""
            }

            let minutes = remainingTime / 60
            let seconds = remainingTime % 60

            return String(format: "%02d:%02d", minutes, seconds)
        case .Quick:
            return "\(answeredQuetions)"
        }
    }

    var body: some View {
        HStack {
            Text("✅ \(correctAnswers)")
                .font(.system(size: correctFontSize, weight: .medium))
                .foregroundStyle(Color(hex: 0x37d447))
                .frame(alignment: .leading)

            Spacer()
            VStack(spacing: 4.0) {
                Text("Points")
                    .font(.system(size: 16.0, weight: .medium))

                Text("\(points)")
                    .font(.system(size: 18.0, weight: .medium))
            }
            Spacer()

            if gameMode != .Infinite {
                ZStack(alignment: .center) {
                    CircularProgressBar(progress: Double(progress), lineWidth: gameMode == .TimeAttack ? 5.0 : 10.0, size: 48.0)
                    Text(progressText)
                        .font(.system(size: 14.0, weight: .regular))
                        .foregroundStyle(.accent)
                }
            }
        }
        .padding(.leading, 16)
        .padding([.trailing], gameMode == .Infinite ? 92.0 : 16.0)
        //		.padding([.top], -42.0)
        .onChange(of: correctAnswers) {
            onCorrectIncrement()
        }
        .onAppear {
            timeAttackTimer?.connect()
        }
        .onDisappear {
            timeAttackTimer?.disconnect()
        }
    }
}
