import SwiftUI

struct AnimatedFormBackgroundComponent: View {
    @State private var animateGradient = false
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(colors: [.blue.opacity(0.3), .purple.opacity(0.2), .pink.opacity(0.1)], startPoint: animateGradient ? .topLeading : .bottomTrailing, endPoint: animateGradient ? .bottomTrailing : .topLeading)
            )
            .ignoresSafeArea()
            .onAppear { animateGradient = true }
    }
}
