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
    
    var body: some View {
        HStack(spacing: 16) {
            // Task content
            VStack(alignment: .leading, spacing: 8) {
                // Title with animated strikethrough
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
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: task.isCompleted)
                
                // Detail text with fade animation
                if !task.detail.isEmpty {
                    Text(task.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .opacity(task.isCompleted ? 0.6 : 1.0)
                        .scaleEffect(task.isCompleted ? 0.95 : 1.0)
                        .animation(.easeInOut(duration: 0.3), value: task.isCompleted)
                }
                
                // Priority indicator (if needed)
                if task.isCompleted {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.caption)
                        Text("Completed")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
                }
            }
            
            Spacer()
            
            // Animated completion button
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    animateCheckmark = true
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
                    // Background glow effect
                    Circle()
                        .fill(.green.opacity(0.2))
                        .frame(width: 40, height: 40)
                        .scaleEffect(showCompletionEffect ? 2.0 : 1.0)
                        .opacity(showCompletionEffect ? 0 : (task.isCompleted ? 0.3 : 0))
                        .animation(.easeOut(duration: 0.6), value: showCompletionEffect)
                    
                    // Main button
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(task.isCompleted ? .green : .gray)
                        .font(.title2)
                        .scaleEffect(animateCheckmark ? 1.3 : 1.0)
                        .rotationEffect(.degrees(animateCheckmark ? 360 : 0))
                        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: animateCheckmark)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: task.isCompleted)
                }
            }
            .buttonStyle(PlainButtonStyle())
            .scaleEffect(isPressed ? 0.9 : 1.0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            // Glassmorphism background
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: task.isCompleted ?
                                [.green.opacity(0.3), .green.opacity(0.1)] :
                                [.blue.opacity(0.3), .purple.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(
                    color: task.isCompleted ? .green.opacity(0.2) : .blue.opacity(0.1),
                    radius: cardHover ? 15 : 8,
                    x: 0,
                    y: cardHover ? 8 : 4
                )
        )
        .scaleEffect(cardHover ? 1.02 : 1.0)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: cardHover)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                animateCheckmark = true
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
        .opacity(task.isCompleted ? 0.8 : 1.0)
        .animation(.easeInOut(duration: 0.3), value: task.isCompleted)
        
        // Floating particles effect when completed
        .overlay(
            CompletionParticlesView(isVisible: showCompletionEffect)
        )
        
        // Breathing animation for important tasks
        .scaleEffect(pulseAnimation ? 1.005 : 1.0)
        .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: pulseAnimation)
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
        
        // Animate particles
        withAnimation(.easeOut(duration: 0.8)) {
            particles = particles.map { particle in
                var newParticle = particle
                newParticle.opacity = 0
                newParticle.scale = 2.0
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

// MARK: - Enhanced Task List View
struct EnhancedTaskListView: View {
    let tasks: [TaskModel]
    let onToggleTask: (TaskModel) -> Void
    
    var body: some View {
        LazyVStack(spacing: 12) {
            ForEach(tasks, id: \.id) { task in
                TaskRow(task: task) {
                    onToggleTask(task)
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .leading)
                        .combined(with: .opacity)
                        .combined(with: .scale(scale: 0.8)),
                    removal: .move(edge: .trailing)
                        .combined(with: .opacity)
                        .combined(with: .scale(scale: 0.8))
                ))
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Compact Task Widget
struct CompactTaskWidget: View {
    let task: TaskModel
    let onToggle: () -> Void
    @State private var animate = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Completion indicator
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isCompleted ? .green : .gray)
                    .font(.title3)
                    .scaleEffect(animate ? 1.1 : 1.0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: animate)
            }
            .buttonStyle(PlainButtonStyle())
            .onTapGesture {
                animate = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    animate = false
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                    .lineLimit(1)
                
                if !task.detail.isEmpty {
                    Text(task.detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        .opacity(task.isCompleted ? 0.7 : 1.0)
        .animation(.easeInOut(duration: 0.3), value: task.isCompleted)
    }
}

#Preview {
    VStack(spacing: 16) {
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
}
