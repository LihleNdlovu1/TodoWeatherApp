import SwiftUI

struct OutfitSuggestionCardComponent: View {
    let text: String
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "tshirt.fill").font(.title2).foregroundStyle(.blue)
                Text("What to Wear Today").font(.headline)
                Spacer()
            }
            Text(text).font(.body).foregroundStyle(.secondary).multilineTextAlignment(.leading)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.2), lineWidth: 1))
        )
    }
}
