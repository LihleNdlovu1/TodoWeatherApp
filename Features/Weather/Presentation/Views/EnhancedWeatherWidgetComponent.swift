import SwiftUI

struct EnhancedWeatherWidgetComponent: View {
    @StateObject private var vm = WeatherViewModel()
    @State private var animate = false
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(vm.currentTemperature).font(.title2).fontWeight(.bold)
                Text(vm.locationName).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            HStack(spacing: 12) {
                VStack { Image(systemName: "sunrise.fill"); Text(vm.sunrise).font(.caption2) }
                VStack { Image(systemName: "sunset.fill"); Text(vm.sunset).font(.caption2) }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(.ultraThinMaterial))
        .onAppear { vm.load(); animate = true }
    }
}
