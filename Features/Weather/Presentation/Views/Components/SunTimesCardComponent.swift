import SwiftUI

struct SunTimesCardComponent: View {
    let sunrise: String
    let sunset: String
    var body: some View {
        VStack(spacing: 16) {
            Text("Sun Times").font(.headline)
            VStack(spacing: 12) {
                sunTimeRow(title: "Sunrise", time: sunrise, icon: "sunrise.fill", color: .orange)
                sunTimeRow(title: "Sunset", time: sunset, icon: "sunset.fill", color: .red)
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
    private func sunTimeRow(title: String, time: String, icon: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.title3).foregroundStyle(color).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                Text(time).font(.subheadline).fontWeight(.semibold)
            }
            Spacer()
        }
    }
}
