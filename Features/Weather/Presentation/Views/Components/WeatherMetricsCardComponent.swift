import SwiftUI

struct WeatherMetricsCardComponent: View {
    let feelsLike: String
    let humidity: String
    var body: some View {
        VStack(spacing: 16) {
            Text("Feels Like").font(.headline)
            VStack(spacing: 8) {
                Text(feelsLike).font(.largeTitle).fontWeight(.bold)
                Text("Humidity \(humidity)").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
