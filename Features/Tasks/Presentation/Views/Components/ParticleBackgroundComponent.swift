import SwiftUI

struct ParticleBackgroundComponent: View {
    struct BackgroundParticle { let id: Int; let x: Double; let y: Double; let size: Double }
    @State private var particles: [BackgroundParticle] = []
    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { p in
                Circle().fill(.white.opacity(0.1)).frame(width: p.size, height: p.size).position(x: p.x, y: p.y)
            }
        }
        .onAppear { generate() }
    }
    private func generate() {
        particles = (0..<8).map { i in .init(id: i, x: .random(in: 0...UIScreen.main.bounds.width), y: .random(in: 0...UIScreen.main.bounds.height), size: .random(in: 20...40)) }
    }
}
