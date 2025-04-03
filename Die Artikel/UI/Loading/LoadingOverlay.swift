import SwiftUI

struct LoadingOverlay: View {
	private var progress: Float?

	init(progress: Float? = nil) {
		self.progress = progress
	}

	var body: some View {
		ZStack {
			Color.black.opacity(0.7)
				.edgesIgnoringSafeArea(.all)

			VStack(spacing: 10) {
				if let progress = progress {
					CircularProgressBar(progress: Double(progress), lineWidth: 4.0, size: 32)
				} else {
					ProgressView()
						.progressViewStyle(CircularProgressViewStyle())
						.scaleEffect(1.5)
				}

				Text("Loading...")
					.font(.headline)
					.foregroundColor(.white)
			}
			.padding(20)
			.background(Color.black.opacity(0.8))
			.cornerRadius(10)
		}
	}
}
