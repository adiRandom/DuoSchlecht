//
//  LongPressButton.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 03.04.2025.
//

import Foundation
import SwiftUI

struct LongPressButton<Label>: View where Label: View {
    @State private var timer: Timer? = nil

    @State private var didLongPress = false

    let action: () -> Void
    let label: () -> Label

    private func onPress() {
        if didLongPress {
            didLongPress = false
            stopTimer()
            return
        }
        
        action()
    }

    var body: some View {
        Button(action: onPress, label: label)
            .onDisappear {
                stopTimer()
            }
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.5)
                    .onEnded { _ in
                        didLongPress = true
                        startTimer()
                    }
            )

    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { _ in
            action()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
