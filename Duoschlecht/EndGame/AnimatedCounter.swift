import SwiftUI

struct AnimatedCounterView: View {
	@State private var counter: Int = 0
	@State private var isAnimating: Bool = false
	@State private var scale: CGFloat = 1.0
	@State private var offsetX: CGFloat = 0.0
	@State private var offsetY: CGFloat = 0.0
	
	let targetNumber: Int
	let duration: Double
	
	var body: some View {
		Text("\(counter)")
			.font(.system(size: 32, weight: .bold, design: .rounded))
			.foregroundStyle(.accent)
			.scaleEffect(scale)
			.offset(x: offsetX, y: offsetY)
			.onAppear {
				startCounting()
			}
	}
	
	private func startCounting() {
		let interval = duration / Double(targetNumber)
		
		Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
			if counter < targetNumber {
				withAnimation(.linear(duration: interval)) {
					counter += 1
				}
			} else {
				timer.invalidate()
				performShakeAnimation()
			}
		}
	}
	
	private func performShakeAnimation() {
		withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
			scale = 2
		}
			
		let shakeAnimation = Animation.easeInOut(duration: 0.3).repeatCount(4, autoreverses: true)
			
		withAnimation(shakeAnimation) {
			offsetX = CGFloat.random(in: -10...10) // Left-right shake
			offsetY = CGFloat.random(in: -5...5) // Small up-down shake
		}
			
		DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
			withAnimation(.spring()) {
				scale = 1.0
				offsetX = 0
				offsetY = 0
			}
		}
	}
}
