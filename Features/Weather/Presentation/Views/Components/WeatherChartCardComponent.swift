import SwiftUI
import Charts

struct HourlyWeatherDataComponent: Identifiable { let id = UUID(); let hour: Int; let temperature: Double }

struct WeatherChartCardComponent: View {
    let data: [HourlyWeatherDataComponent]
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("24-Hour Forecast").font(.headline)
            Chart(data) { item in
                LineMark(x: .value("Hour", item.hour), y: .value("Temperature", item.temperature))
                AreaMark(x: .value("Hour", item.hour), y: .value("Temperature", item.temperature))
                    .foregroundStyle(LinearGradient(colors: [.blue.opacity(0.3), .clear], startPoint: .top, endPoint: .bottom))
            }
            .frame(height: 200)
        }
        .padding(24)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
