import SwiftUI

struct GlowingBackground: View {
    var baseColor: Color
    var pulseColor: Color

    // Animate internal state when baseColor changes
    @State private var currentColor: Color = .black
    @State private var currentPulseColor: Color = .black
    @State private var animateShift: Bool = false

    var body: some View {
        ZStack {
            currentColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.8), value: currentColor)

            // Top-left glowing circle
            Circle()
                .fill(
                    currentPulseColor
                        .opacity(animateShift ? 0.5 : 0.2)
                )
                .frame(width: animateShift ? 300 : 250)
                .blur(radius: 100)
                .offset(x: animateShift ? -150 : -130, y: animateShift ? -200 : -180)

            // Bottom-right glowing circle
            Circle()
                .fill(currentPulseColor.opacity(animateShift ? 0.5 : 0.2))
                .frame(width: animateShift ? 400 : 350)
                .blur(radius: 120)
                .offset(x: animateShift ? 150 : 130, y: animateShift ? 200 : 180)
        }
        .onAppear {
            currentColor = baseColor
            currentPulseColor = pulseColor
            withAnimation(Animation.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                animateShift.toggle()
            }
        }
        .onChange(of: baseColor) { _, newColor in
            withAnimation(.easeInOut(duration: 0.3)) {
                currentColor = newColor
            }
        }

        .onChange(of: pulseColor) { _, newColor in
            withAnimation(.easeInOut(duration: 0.3)) {
                currentPulseColor = newColor
            }
        }
    }
}
