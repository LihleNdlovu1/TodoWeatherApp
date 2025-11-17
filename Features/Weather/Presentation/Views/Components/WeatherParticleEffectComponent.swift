import SwiftUI

struct WeatherParticleEffectComponent: View {
    struct Particle { let id: UUID; let x: Double; let y: Double; let size: Double; let duration: Double }
    @State private var particles: [Particle] = []
    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { p in
                Circle().fill(.white.opacity(0.3)).frame(width: p.size, height: p.size).position(x: p.x, y: p.y)
            }
        }
        .onAppear { generate() }
    }
    private func generate() {
        particles = (0..<20).map { _ in .init(id: UUID(), x: .random(in: 0...UIScreen.main.bounds.width), y: .random(in: -100...UIScreen.main.bounds.height), size: .random(in: 2...6), duration: .random(in: 5...15)) }
    }
}
