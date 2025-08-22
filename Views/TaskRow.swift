//
//  TaskRow.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import SwiftUI
import SwiftData

struct TaskRow: View {
    let task: TaskModel
    let onToggle: () -> Void
    
    // Animation states
    @State private var isPressed = false
    @State private var animateCheckmark = false
    @State private var showCompletionEffect = false
    @State private var cardHover = false
    @State private var pulseAnimation = false
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        HStack(spacing: 16) {
            // 3D Checkmark button with isometric perspective
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    animateCheckmark = true
                    rotationAngle += 180
                    if !task.isCompleted {
                        showCompletionEffect = true
                    }
                }
                
                // Haptic feedback
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
                
                // Delay the actual toggle to show animation
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    onToggle()
                }
                
                // Reset animations
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    animateCheckmark = false
                    showCompletionEffect = false
                }
            }) {
                ZStack {
                    // 3D Shadow layer
                    Circle()
                        .fill(Color.black.opacity(0.15))
                        .frame(width: 32, height: 32)
                        .offset(x: 2, y: 2)
                        .blur(radius: 4)
                    
                    // Main checkmark with isometric effect
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(task.isCompleted ? .green : .gray)
                        .font(.title2)
                        .frame(width: 30, height: 30)
                        .rotation3DEffect(
                            .degrees(15),
                            axis: (x: 1, y: -1, z: 0)
                        )
                        .rotation3DEffect(
                            .degrees(rotationAngle),
                            axis: (x: 0, y: 0, z: 1)
                        )
                        .scaleEffect(animateCheckmark ? 1.2 : 1.0)
                        .shadow(color: task.isCompleted ? .green.opacity(0.4) : .clear, radius: 8)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // Task content with 3D layering
            VStack(alignment: .leading, spacing: 8) {
                // Title with 3D text effect
                Text(task.title)
                    .font(.headline)
                    .fontWeight(.medium)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(
                        task.isCompleted ?
                        AnyShapeStyle(.secondary) :
                        AnyShapeStyle(
                            LinearGradient(
                                colors: [.primary, .blue.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    )
                    .scaleEffect(task.isCompleted ? 0.95 : 1.0)
                    .rotation3DEffect(
                        .degrees(task.isCompleted ? 1 : 0),
                        axis: (x: 0, y: 1, z: 0)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 1, x: 1, y: 1)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: task.isCompleted)
                
                // Detail text with 3D depth
                if !task.detail.isEmpty {
                    Text(task.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .opacity(task.isCompleted ? 0.6 : 1.0)
                        .scaleEffect(task.isCompleted ? 0.95 : 1.0)
                        .rotation3DEffect(
                            .degrees(task.isCompleted ? 0.5 : 0),
                            axis: (x: 1, y: 0, z: 0)
                        )
                        .animation(.easeInOut(duration: 0.3), value: task.isCompleted)
                }
                
                // Completion status with 3D badge
                if task.isCompleted {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.caption)
                            .rotation3DEffect(
                                .degrees(20),
                                axis: (x: 1, y: 1, z: 0)
                            )
                        Text("Completed")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.green.opacity(0.1))
                            .rotation3DEffect(
                                .degrees(5),
                                axis: (x: 1, y: -1, z: 0)
                            )
                            .shadow(color: .green.opacity(0.2), radius: 4, x: 2, y: 2)
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            // Enhanced glassmorphism with 3D depth
            ZStack {
                // Deep shadow layer
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black.opacity(0.1))
                    .offset(x: 4, y: 4)
                    .blur(radius: 6)
                
                // Main glass layer with isometric transform
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: task.isCompleted ?
                                    [.green.opacity(0.4), .green.opacity(0.1)] :
                                    [.blue.opacity(0.4), .purple.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .rotation3DEffect(
                        .degrees(cardHover ? 3 : 1),
                        axis: (x: 1, y: -1, z: 0)
                    )
                    .shadow(
                        color: task.isCompleted ? .green.opacity(0.25) : .blue.opacity(0.15),
                        radius: cardHover ? 18 : 10,
                        x: cardHover ? 6 : 3,
                        y: cardHover ? 10 : 6
                    )
                
                // Highlight edge for 3D effect
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.6), .white.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .center
                        ),
                        lineWidth: 0.5
                    )
                    .rotation3DEffect(
                        .degrees(cardHover ? 3 : 1),
                        axis: (x: 1, y: -1, z: 0)
                    )
            }
        )
        .scaleEffect(cardHover ? 1.03 : 1.0)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .rotation3DEffect(
            .degrees(isPressed ? -2 : 0),
            axis: (x: 1, y: 0, z: 0)
        )
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: cardHover)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                animateCheckmark = true
                rotationAngle += 180
                if !task.isCompleted {
                    showCompletionEffect = true
                }
            }
            
            // Haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                onToggle()
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                animateCheckmark = false
                showCompletionEffect = false
            }
        }
        .onLongPressGesture(minimumDuration: 0) { pressing in
            withAnimation(.easeInOut(duration: 0.2)) {
                isPressed = pressing
            }
        } perform: {}
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.3)) {
                cardHover = hovering
            }
        }
        .opacity(task.isCompleted ? 0.85 : 1.0)
        .animation(.easeInOut(duration: 0.3), value: task.isCompleted)
        
        // Floating particles effect when completed
        .overlay(
            CompletionParticlesView(isVisible: showCompletionEffect)
        )
        
        // Enhanced breathing animation with 3D rotation
        .scaleEffect(pulseAnimation ? 1.008 : 1.0)
        .rotation3DEffect(
            .degrees(pulseAnimation ? 0.5 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: pulseAnimation)
        .onAppear {
            // Start subtle pulse for incomplete tasks
            if !task.isCompleted {
                pulseAnimation = true
            }
        }
        .onChange(of: task.isCompleted) { _, newValue in
            pulseAnimation = !newValue
        }
    }
}

// MARK: - Completion Particles Effect
struct CompletionParticlesView: View {
    let isVisible: Bool
    @State private var particles: [ParticleModel] = []
    
    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { particle in
                Circle()
                    .fill(.green)
                    .frame(width: particle.size, height: particle.size)
                    .position(x: particle.x, y: particle.y)
                    .opacity(particle.opacity)
                    .scaleEffect(particle.scale)
                    .rotation3DEffect(
                        .degrees(Double(particle.id) * 30),
                        axis: (x: 1, y: 1, z: 0)
                    )
            }
        }
        .onChange(of: isVisible) { _, visible in
            if visible {
                generateParticles()
            }
        }
    }
    
    private func generateParticles() {
        particles = (0..<12).map { i in
            let angle = Double(i) * (360.0 / 12.0) * .pi / 180.0
            return ParticleModel(
                id: i,
                x: 150 + cos(angle) * Double.random(in: 20...60),
                y: 30 + sin(angle) * Double.random(in: 20...60),
                size: Double.random(in: 4...8),
                opacity: 1.0,
                scale: 1.0
            )
        }
        
        // Animate particles with 3D rotation
        withAnimation(.easeOut(duration: 0.8)) {
            particles = particles.map { particle in
                var newParticle = particle
                newParticle.opacity = 0
                newParticle.scale = 2.5
                return newParticle
            }
        }
    }
}

struct ParticleModel {
    let id: Int
    var x: Double
    var y: Double
    let size: Double
    var opacity: Double
    var scale: Double
}

// MARK: - Enhanced Task List View with 3D Grid
//struct EnhancedTaskListView: View {
//    let tasks: [TaskModel]
//    let onToggleTask: (TaskModel) -> Void
//    
//    var body: some View {
//        LazyVStack(spacing: 16) {
//            ForEach(Array(tasks.enumerated()), id: \.element.id) { index, task in
//                TaskRow(task: task) {
//                    onToggleTask(task)
//                }
//                .rotation3DEffect(
//                    .degrees(Double(index) * 0.8),
//                    axis: (x: 0, y: 1, z: 0)
//                )
//                .offset(x: CGFloat(index % 2) * 4) // Subtle isometric offset
//                .transition(.asymmetric(
//                    insertion: .move(edge: .leading)
//                        .combined(with: .opacity)
//                        .combined(with: .scale(scale: 0.8))
//                        .combined(with: .rotation3D(
//                            angle: .degrees(90),
//                            axis: (x: 1, y: 0, z: 0)
//                        )),
//                    removal: .move(edge: .trailing)
//                        .combined(with: .opacity)
//                        .combined(with: .scale(scale: 0.8))
//                        .combined(with: .rotation3D(
//                            angle: .degrees(-90),
//                            axis: (x: 1, y: 0, z: 0)
//                        ))
//                ))
//            }
//        }
//        .padding(.horizontal)
//        .rotation3DEffect(
//            .degrees(1),
//            axis: (x: 0, y: 1, z: 0)
//        )
//    }
//}

// MARK: - Compact Task Widget with Isometric Design
struct CompactTaskWidget: View {
    let task: TaskModel
    let onToggle: () -> Void
    @State private var animate = false
    @State private var hoverEffect = false
    
    var body: some View {
        HStack(spacing: 12) {
            // 3D Completion indicator
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    animate = true
                    onToggle()
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    animate = false
                }
            }) {
                ZStack {
                    // 3D shadow
                    Circle()
                        .fill(Color.black.opacity(0.1))
                        .frame(width: 24, height: 24)
                        .offset(x: 1, y: 1)
                    
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(task.isCompleted ? .green : .gray)
                        .font(.title3)
                        .rotation3DEffect(
                            .degrees(10),
                            axis: (x: 1, y: -1, z: 0)
                        )
                        .scaleEffect(animate ? 1.15 : 1.0)
                        .shadow(color: task.isCompleted ? .green.opacity(0.3) : .clear, radius: 4)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                    .lineLimit(1)
                    .rotation3DEffect(
                        .degrees(task.isCompleted ? 0.5 : 0),
                        axis: (x: 0, y: 1, z: 0)
                    )
                
                if !task.detail.isEmpty {
                    Text(task.detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .rotation3DEffect(
                            .degrees(task.isCompleted ? 0.3 : 0),
                            axis: (x: 1, y: 0, z: 0)
                        )
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(
            ZStack {
                // 3D shadow layer
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.black.opacity(0.08))
                    .offset(x: 2, y: 2)
                
                // Main background with isometric perspective
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .rotation3DEffect(
                        .degrees(hoverEffect ? 2 : 0.5),
                        axis: (x: 1, y: -1, z: 0)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
                    )
            }
        )
        .shadow(color: .black.opacity(0.1), radius: hoverEffect ? 8 : 5, x: 0, y: hoverEffect ? 4 : 2)
        .scaleEffect(hoverEffect ? 1.02 : 1.0)
        .rotation3DEffect(
            .degrees(hoverEffect ? 1 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .opacity(task.isCompleted ? 0.75 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: hoverEffect)
        .animation(.easeInOut(duration: 0.3), value: task.isCompleted)
        .onHover { hovering in
            hoverEffect = hovering
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        TaskRow(
            task: TaskModel(
                title: "Complete SwiftUI Project",
                detail: "Add animations and glassmorphism effects to the weather app",
                isCompleted: false
            )
        ) {
            
        }
        
        TaskRow(
            task: TaskModel(
                title: "Review Code",
                detail: "Check for any bugs and optimize performance",
                isCompleted: true
            )
        ) {
           
        }
        
        CompactTaskWidget(
            task: TaskModel(
                title: "Quick Task",
                detail: "This is a compact version",
                isCompleted: false
            )
        ) {
            // Toggle action
        }
    }
    .padding()
    .background(
        LinearGradient(
            colors: [.blue.opacity(0.3), .purple.opacity(0.2)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    )
    .rotation3DEffect(
        .degrees(2),
        axis: (x: 1, y: 0, z: 0)
    )
}
