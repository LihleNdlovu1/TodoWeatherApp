import SwiftUI

struct AnimatedWeatherBackgroundComponent: View {
    let condition: String
    @State private var animateGradient = false
    var body: some View {
        Rectangle()
            .fill(gradient)
            .ignoresSafeArea()
            .onAppear { animateGradient = true }
    }
    private var gradient: LinearGradient {
        let colors: [Color] = {
            if condition.lowercased().contains("sun") || condition.lowercased().contains("clear") {
                return [.orange.opacity(0.8), .yellow.opacity(0.6), .blue.opacity(0.4)]
            } else if condition.lowercased().contains("cloud") {
                return [.gray.opacity(0.6), .blue.opacity(0.4), .purple.opacity(0.3)]
            } else if condition.lowercased().contains("rain") {
                return [.blue.opacity(0.7), .gray.opacity(0.5), .black.opacity(0.3)]
            } else if condition.lowercased().contains("snow") {
                return [.white.opacity(0.8), .blue.opacity(0.4), .purple.opacity(0.3)]
            } else {
                return [.blue.opacity(0.6), .purple.opacity(0.4), .pink.opacity(0.3)]
            }
        }()
        return LinearGradient(colors: colors, startPoint: animateGradient ? .topLeading : .bottomTrailing, endPoint: animateGradient ? .bottomTrailing : .topLeading)
    }
}
