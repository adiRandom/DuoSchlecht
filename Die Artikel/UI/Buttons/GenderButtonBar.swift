//
//  GenderButtonBar.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 07.03.2025.
//

import SwiftUI

struct GenderButtonBar: View {
    let correctAnswer: Gender
    let onAnswer: (Gender) -> Void
    let selectedGender: Gender?

    init(correctAnswer: Gender, selectedGender: Gender?, onAnswer: @escaping (Gender) -> Void, ) {
        self.correctAnswer = correctAnswer
        self.onAnswer = onAnswer
        self.selectedGender = selectedGender
    }

    private func getButtonSize(
        containerWidth: CGFloat,
        spacing: CGFloat = 8,
        isCorrectAnswer: Bool = false,
    ) -> CGFloat {
        let availableWidth = containerWidth - (spacing * 2)
        let didPressCorrectAnswer = selectedGender == correctAnswer
        let didPress = selectedGender != nil
        
        if didPress && didPressCorrectAnswer {
            return isCorrectAnswer ? availableWidth : 0
        } else {
            return availableWidth / 3
        }
    }

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 8) {
                GenderButton(
                    gender: .Male,
                    wrongAnswer: correctAnswer != .Male,
                    highlight: selectedGender == .Male,
                    isClickable: selectedGender == nil
                ) {
                    onAnswer(.Male)
                }
                .frame(width:
                    getButtonSize(
                        containerWidth: geometry.size.width,
                        isCorrectAnswer: correctAnswer == .Male,
                    )
                )
                GenderButton(
                    gender: .Female,
                    wrongAnswer: correctAnswer != .Female,
                    highlight: selectedGender == .Female,
                    isClickable: selectedGender == nil
                ) {
                    onAnswer(.Female)
                }
                .frame(width:
                    getButtonSize(
                        containerWidth: geometry.size.width,
                        isCorrectAnswer: correctAnswer == .Female,
                    )
                )

                GenderButton(
                    gender: .Neuter,
                    wrongAnswer: correctAnswer != .Neuter,
                    highlight: selectedGender == .Neuter,
                    isClickable: selectedGender == nil
                ) {
                    onAnswer(.Neuter)
                }
                .frame(width:
                    getButtonSize(
                        containerWidth: geometry.size.width,
                        isCorrectAnswer: correctAnswer == .Neuter,
                    )
                )
            }
        }
        .padding([.leading, .trailing], 8)
    }
}

#Preview("Button bar") {
    @State @Previewable var highlightButtons = false

    GenderButtonBar(correctAnswer: .Male, selectedGender: nil) { _ in
        highlightButtons = true
    }
}
