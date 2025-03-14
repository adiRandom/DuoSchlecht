import SwiftUI

struct LoadingOverlay: View {
	var body: some View {
		ZStack {
			Color.black.opacity(0.7)
				.edgesIgnoringSafeArea(.all)
			
			VStack(spacing: 10) {
				ProgressView()
					.progressViewStyle(CircularProgressViewStyle())
					.scaleEffect(1.5)
				
				Text("Loading...")
					.font(.headline)
					.foregroundColor(.white)
			}
			.padding(20)
			.background(Color.black.opacity(0.7))
			.cornerRadius(10)
		}
	}
}
