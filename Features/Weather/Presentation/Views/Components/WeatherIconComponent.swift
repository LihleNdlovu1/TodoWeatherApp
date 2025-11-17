import SwiftUI

struct WeatherIconComponent: View {
    let condition: String
    @State private var animate = false
    var body: some View {
        Group {
            if condition.lowercased().contains("sun") || condition.lowercased().contains("clear") {
                Image(systemName: "sun.max.fill").foregroundStyle(.yellow)
            } else if condition.lowercased().contains("cloud") {
                Image(systemName: "cloud.fill").foregroundStyle(.gray)
            } else if condition.lowercased().contains("rain") {
                Image(systemName: "cloud.rain.fill").foregroundStyle(.blue)
            } else if condition.lowercased().contains("snow") {
                Image(systemName: "cloud.snow.fill").foregroundStyle(.white)
            } else {
                Image(systemName: "sun.max.fill").foregroundStyle(.yellow)
            }
        }
        .font(.system(size: 60))
        .shadow(color: .black.opacity(0.2), radius: 10)
        .scaleEffect(animate ? 1.1 : 1.0)
        .onAppear { animate = true }
    }
}
