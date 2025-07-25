//
//  ToggleIconButton.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 24.07.2025.
//

import SwiftUI

struct ToggleIconButton: View {
    var unselectedColor: Color
    var selectedColor: Color

    // Emojis
    var unselectedIcon: String
    var selectedIcon: String

    var hint: String
    @State var showHint: Bool = false
    @Binding var isSelected: Bool

    func displayHint() {
        withAnimation(.easeInOut(duration: 0.3)) {
            showHint = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeInOut(duration: 0.3)) {
                showHint = false
            }
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            Text(hint)
                .padding(4)
                .background(.gray.opacity(0.8))
                .clipShape(.rect(cornerRadius: 10))
                .foregroundStyle(.white)
                .font(.system(size: 14, weight: .bold))
                .opacity(showHint ? 1 : 0)
                .allowsHitTesting(false)
                .offset(y: -30)
            Button(action: {
                isSelected.toggle()
                self.displayHint()
            }) {
                Text(isSelected ? selectedIcon : unselectedIcon)
                    .frame(height: 50)
            }
            .font(.system(size: 32))
            .background(
                (isSelected ? selectedColor : unselectedColor)
                    .shadow(
                        .inner(color: Color.black.opacity(0.3), radius: 4, x: -2, y: -4)
                    )
                    .shadow(
                        .inner(color: .white.opacity(0.3), radius: 4, x: 2, y: 4)
                    )
            )
            .clipShape(.rect(cornerRadius: 10))
            .buttonStyle(.bordered)
        }
        .frame(minWidth: 112)

    }
}
